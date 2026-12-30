using System;

namespace AVM.Business
{
    /// <summary>
    /// Kira listelerinde gösterilen satır.
    /// </summary>
    public class RentRow
    {
        public int RentId { get; set; }
        public DateTime Period { get; set; }
        public string StoreName { get; set; }
        public string TenantName { get; set; }
        public DateTime DueDate { get; set; }
        public decimal Amount { get; set; }
        public decimal LateFee { get; set; }
        public decimal PaidAmount { get; set; }
        public decimal RemainingAmount { get; set; }
        public string PaidStatus { get; set; }
        public DateTime? PaidDate { get; set; }
    }
}
