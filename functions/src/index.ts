import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

// Inicializar Firebase Admin
admin.initializeApp();

const db = admin.firestore();

// Webhook de confirmación de pago de Payphone
export const payphoneWebhook = functions.https.onRequest(async (req, res) => {
  try {
    // Verificar método POST
    if (req.method !== "POST") {
      res.status(405).send("Method Not Allowed");
      return;
    }

    const {transactionId, status, reference, amount, clientTransactionId} = req.body;

    functions.logger.info("Payphone webhook received:", {
      transactionId,
      status,
      reference,
      amount,
      clientTransactionId,
    });

    // Verificar que el pago fue exitoso
    if (status !== "Approved") {
      functions.logger.warn("Payment not approved:", status);
      res.status(200).json({message: "Payment not approved"});
      return;
    }

    // El 'reference' debe ser el orderId
    const orderId = reference;

    // Obtener la orden
    const orderRef = db.collection("orders").doc(orderId);
    const orderDoc = await orderRef.get();

    if (!orderDoc.exists) {
      functions.logger.error("Order not found:", orderId);
      res.status(404).json({error: "Order not found"});
      return;
    }

    const orderData = orderDoc.data();

    // Verificar que la orden está en estado reservado
    if (orderData?.status !== "reserved") {
      functions.logger.warn("Order not in reserved status:", orderData?.status);
      res.status(400).json({error: "Order not in reserved status"});
      return;
    }

    // Actualizar la orden a pagada
    await orderRef.update({
      status: "paid",
      paymentId: transactionId,
      paymentMethod: "payphone",
      paidAt: admin.firestore.FieldValue.serverTimestamp(),
    });

    functions.logger.info("Order updated to paid:", orderId);

    res.status(200).json({
      message: "Payment processed successfully",
      orderId: orderId,
    });
  } catch (error) {
    functions.logger.error("Error processing webhook:", error);
    res.status(500).json({error: "Internal server error"});
  }
});

// Función para limpiar reservas expiradas (ejecutar cada 5 minutos)
export const cleanExpiredReservations = functions.pubsub
  .schedule("every 5 minutes")
  .onRun(async (context) => {
    try {
      const now = admin.firestore.Timestamp.now();
      const fiveMinutesAgo = new Date(now.toMillis() - 5 * 60 * 1000);

      // Buscar órdenes reservadas hace más de 5 minutos
      const expiredOrders = await db
        .collection("orders")
        .where("status", "==", "reserved")
        .where("reservedAt", "<=", admin.firestore.Timestamp.fromDate(fiveMinutesAgo))
        .get();

      functions.logger.info(`Found ${expiredOrders.size} expired reservations`);

      const batch = db.batch();

      for (const doc of expiredOrders.docs) {
        const orderData = doc.data();

        // Marcar orden como expirada
        batch.update(doc.ref, {
          status: "expired",
          cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
          cancellationReason: "Reservation timeout",
        });

        // Devolver el stock
        const stockRef = db.collection("daily_stock").doc(orderData.stockId);
        batch.update(stockRef, {
          availableQuantity: admin.firestore.FieldValue.increment(1),
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      functions.logger.info(`Cleaned ${expiredOrders.size} expired reservations`);

      return null;
    } catch (error) {
      functions.logger.error("Error cleaning expired reservations:", error);
      throw error;
    }
  });

// Función para generar estadísticas diarias
export const generateDailyStats = functions.pubsub
  .schedule("every day 23:59")
  .timeZone("America/Guayaquil")
  .onRun(async (context) => {
    try {
      const today = new Date();
      today.setHours(0, 0, 0, 0);
      const tomorrow = new Date(today);
      tomorrow.setDate(tomorrow.getDate() + 1);

      // Obtener todas las órdenes del día
      const ordersSnapshot = await db
        .collection("orders")
        .where("createdAt", ">=", admin.firestore.Timestamp.fromDate(today))
        .where("createdAt", "<", admin.firestore.Timestamp.fromDate(tomorrow))
        .get();

      const orders = ordersSnapshot.docs.map((doc) => doc.data());

      // Calcular estadísticas
      const totalOrders = orders.length;
      const paidOrders = orders.filter((o) => o.status === "paid" || o.status === "picked_up").length;
      const totalRevenue = orders
        .filter((o) => o.status === "paid" || o.status === "picked_up")
        .reduce((sum, o) => sum + (o.amount || 0), 0);

      // Guardar estadísticas
      await db.collection("daily_stats").add({
        date: admin.firestore.Timestamp.fromDate(today),
        totalOrders,
        paidOrders,
        totalRevenue,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      functions.logger.info("Daily stats generated:", {
        totalOrders,
        paidOrders,
        totalRevenue,
      });

      return null;
    } catch (error) {
      functions.logger.error("Error generating daily stats:", error);
      throw error;
    }
  });

// Función para notificar a restaurantes sobre nuevos pedidos
export const notifyStoreNewOrder = functions.firestore
  .document("orders/{orderId}")
  .onCreate(async (snap, context) => {
    try {
      const order = snap.data();

      if (order.status !== "paid") {
        return null;
      }

      // Obtener información de la tienda
      const storeDoc = await db.collection("stores").doc(order.storeId).get();
      const storeData = storeDoc.data();

      if (!storeData) {
        functions.logger.error("Store not found:", order.storeId);
        return null;
      }

      // TODO: Enviar notificación push o email al restaurante
      functions.logger.info("New order notification:", {
        orderId: snap.id,
        storeId: order.storeId,
        storeName: storeData.name,
        amount: order.amount,
      });

      return null;
    } catch (error) {
      functions.logger.error("Error notifying store:", error);
      return null;
    }
  });

