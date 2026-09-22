const Fee = require("../models/Fee");
const FeePayment = require("../models/FeePayment");

const getStudentFees = (studentId) => Fee.find({ student: studentId }).sort({ dueDate: 1 });

const recordPayment = async (payload) => {
    const payment = await FeePayment.create(payload);
    const fee = await Fee.findById(payload.fee);

    if (fee) {
        fee.paidAmount += payload.amount;
        fee.status = fee.paidAmount >= fee.amount ? "paid" : "partial";
        await fee.save();
    }

    return payment;
};

module.exports = { getStudentFees, recordPayment };