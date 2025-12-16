import * as functions from "firebase-functions";
import * as admin from "firebase-admin";
import axios from "axios";

const db = admin.firestore();

// Configuración de Payphone desde Firebase Config (seguro para producción)
const PAYPHONE_CONFIG = functions.config().payphone || {};
const PAYPHONE_TOKEN = PAYPHONE_CONFIG.token || process.env.PAYPHONE_TOKEN;
const PAYPHONE_STORE_CODE = PAYPHONE_CONFIG.store_code || process.env.PAYPHONE_STORE_CODE;
const PAYPHONE_API_URL = "https://pay.payphonetodoesposible.com/api";

// Función auxiliar para verificar el estado del pago con Payphone
export const verifyPayphonePayment = async (
  transactionId: string,
  token?: string
): Promise<any> => {
  try {
    const response = await axios.post(
      `${PAYPHONE_API_URL}/button/Confirm`,
      {
        token: token || PAYPHONE_TOKEN,
        transactionId: transactionId,
      }
    );

    return response.data;
  } catch (error) {
    functions.logger.error("Error verifying Payphone payment:", error);
    throw error;
  }
};

// Función para procesar el pago manualmente (si el webhook falla)
export const processPaymentManual = functions.https.onCall(
  async (data, context) => {
    try {
      // Verificar que el usuario esté autenticado
      if (!context.auth) {
        throw new functions.https.HttpsError(
          "unauthenticated",
          "User must be authenticated"
        );
      }

      const {orderId, transactionId} = data;

      if (!orderId || !transactionId) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          "Missing required parameters"
        );
      }

      // Obtener la orden
      const orderRef = db.collection("orders").doc(orderId);
      const orderDoc = await orderRef.get();

      if (!orderDoc.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Order not found"
        );
      }

      const orderData = orderDoc.data();

      // Verificar que el usuario es el dueño de la orden
      if (orderData?.userId !== context.auth.uid) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Not authorized"
        );
      }

      // Verificar que la orden está en estado reservado
      if (orderData?.status !== "reserved") {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Order not in reserved status"
        );
      }

      // Actualizar la orden a pagada
      await orderRef.update({
        status: "paid",
        paymentId: transactionId,
        paymentMethod: "payphone",
        paidAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return {
        success: true,
        message: "Payment processed successfully",
      };
    } catch (error) {
      functions.logger.error("Error processing manual payment:", error);
      throw error;
    }
  }
);

// Función para calcular comisiones y pagos a restaurantes
export const calculateRestaurantPayouts = functions.https.onCall(
  async (data, context) => {
    try {
      // Verificar que el usuario esté autenticado y sea admin
      if (!context.auth) {
        throw new functions.https.HttpsError(
          "unauthenticated",
          "User must be authenticated"
        );
      }

      const userDoc = await db.collection("users").doc(context.auth.uid).get();
      const userData = userDoc.data();

      if (userData?.role !== "admin") {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Only admins can access this function"
        );
      }

      const {startDate, endDate} = data;

      // Obtener todas las órdenes pagadas en el rango de fechas
      let query = db
        .collection("orders")
        .where("status", "in", ["paid", "picked_up"]);

      if (startDate) {
        query = query.where("paidAt", ">=", admin.firestore.Timestamp.fromDate(new Date(startDate)));
      }

      if (endDate) {
        query = query.where("paidAt", "<=", admin.firestore.Timestamp.fromDate(new Date(endDate)));
      }

      const ordersSnapshot = await query.get();
      const orders = ordersSnapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));

      // Agrupar por tienda y calcular totales
      const storePayouts: { [key: string]: any } = {};

      for (const order of orders) {
        const storeId = order.storeId;

        if (!storePayouts[storeId]) {
          const storeDoc = await db.collection("stores").doc(storeId).get();
          const storeData = storeDoc.data();

          storePayouts[storeId] = {
            storeId,
            storeName: storeData?.name || "Unknown",
            totalOrders: 0,
            totalRevenue: 0,
            platformCommission: 0,
            netAmount: 0,
          };
        }

        const amount = order.amount || 0;
        const commission = amount * 0.15; // 15% comisión

        storePayouts[storeId].totalOrders++;
        storePayouts[storeId].totalRevenue += amount;
        storePayouts[storeId].platformCommission += commission;
        storePayouts[storeId].netAmount += (amount - commission);
      }

      return {
        payouts: Object.values(storePayouts),
        totalOrders: orders.length,
        totalRevenue: orders.reduce((sum, o) => sum + (o.amount || 0), 0),
      };
    } catch (error) {
      functions.logger.error("Error calculating payouts:", error);
      throw error;
    }
  }
);

