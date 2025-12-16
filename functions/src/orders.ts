import * as functions from "firebase-functions";
import * as admin from "firebase-admin";

const db = admin.firestore();

// Validar que haya stock disponible antes de crear orden
export const validateStockBeforeOrder = functions.https.onCall(
  async (data, context) => {
    try {
      if (!context.auth) {
        throw new functions.https.HttpsError(
          "unauthenticated",
          "User must be authenticated"
        );
      }

      const {stockId} = data;

      if (!stockId) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          "Stock ID is required"
        );
      }

      const stockRef = db.collection("daily_stock").doc(stockId);
      const stockDoc = await stockRef.get();

      if (!stockDoc.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Stock not found"
        );
      }

      const stockData = stockDoc.data();

      if (!stockData?.active) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Stock is not active"
        );
      }

      if ((stockData?.availableQuantity || 0) <= 0) {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Stock not available"
        );
      }

      return {
        available: true,
        availableQuantity: stockData.availableQuantity,
      };
    } catch (error) {
      functions.logger.error("Error validating stock:", error);
      throw error;
    }
  }
);

// Cancelar orden y devolver stock
export const cancelOrder = functions.https.onCall(
  async (data, context) => {
    try {
      if (!context.auth) {
        throw new functions.https.HttpsError(
          "unauthenticated",
          "User must be authenticated"
        );
      }

      const {orderId, reason} = data;

      if (!orderId) {
        throw new functions.https.HttpsError(
          "invalid-argument",
          "Order ID is required"
        );
      }

      const orderRef = db.collection("orders").doc(orderId);
      const orderDoc = await orderRef.get();

      if (!orderDoc.exists) {
        throw new functions.https.HttpsError(
          "not-found",
          "Order not found"
        );
      }

      const orderData = orderDoc.data();

      // Verificar permisos
      const userDoc = await db.collection("users").doc(context.auth.uid).get();
      const userData = userDoc.data();

      const isOwner = orderData?.userId === context.auth.uid;
      const isStoreOwner = orderData?.storeId === userData?.storeId;
      const isAdmin = userData?.role === "admin";

      if (!isOwner && !isStoreOwner && !isAdmin) {
        throw new functions.https.HttpsError(
          "permission-denied",
          "Not authorized to cancel this order"
        );
      }

      // Solo se pueden cancelar órdenes reservadas o pagadas (no retiradas)
      if (orderData?.status === "picked_up") {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Cannot cancel picked up order"
        );
      }

      if (orderData?.status === "cancelled" || orderData?.status === "expired") {
        throw new functions.https.HttpsError(
          "failed-precondition",
          "Order already cancelled"
        );
      }

      // Usar transacción para garantizar consistencia
      await db.runTransaction(async (transaction) => {
        // Devolver stock si está reservado o pagado
        if (orderData?.status === "reserved" || orderData?.status === "paid") {
          const stockRef = db.collection("daily_stock").doc(orderData.stockId);
          const stockDoc = await transaction.get(stockRef);

          if (stockDoc.exists) {
            transaction.update(stockRef, {
              availableQuantity: admin.firestore.FieldValue.increment(1),
              updatedAt: admin.firestore.FieldValue.serverTimestamp(),
            });
          }
        }

        // Marcar orden como cancelada
        transaction.update(orderRef, {
          status: "cancelled",
          cancelledAt: admin.firestore.FieldValue.serverTimestamp(),
          cancellationReason: reason || "Cancelled by user",
        });
      });

      return {
        success: true,
        message: "Order cancelled successfully",
      };
    } catch (error) {
      functions.logger.error("Error cancelling order:", error);
      throw error;
    }
  }
);

