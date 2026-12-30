using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace AVM.Core.Entities
{
    public class Contract
    {
        public int ContractId { get; set; }
        public int TenantId { get; set; }
        public DateTime StartDate { get; set; }
        public DateTime EndDate { get; set; }
        public decimal MonthlyRent { get; set; }
        public decimal DepositAmount { get; set; }
        public int PaymentDay { get; set; }

        /// <summary>Ciro payı yüzdesi. 0 ise kira sabittir.</summary>
        public decimal TurnoverRate { get; set; }
        
        public string FilePath { get; set; }
    }
}
