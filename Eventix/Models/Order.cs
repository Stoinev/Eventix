using Eventix.Areas.Identity.Data;
using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Eventix.Models
{
    public class Order
    {
        public int Id { get; set; }

        [Required]
        public string UserId { get; set; }

        [ForeignKey("UserId")]
        public AppUser? User { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.Now;

        [DataType(DataType.Currency)]
        public decimal TotalPrice { get; set; }

        public OrderStatus Status { get; set; } = OrderStatus.Pending;

        public ICollection<OrderItem>? OrderItems { get; set; }

        public enum OrderStatus
        {
            Pending,
            Paid,
            Cancelled,
            Failed,
            Refunded
        }
    }
}
