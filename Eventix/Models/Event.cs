using Eventix.Areas.Identity.Data;
using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Eventix.Models
{
    public class Event
    {
        public int Id { get; set; }

        [Required]
        [MaxLength(200)]
        public string Title { get; set; }

        [MaxLength(1000)]
        public string? Description { get; set; }

        [Required]
        [MaxLength(300)]
        public string Location { get; set; }

        [Required]
        public DateTime StartDate { get; set; }

        [Required]
        public DateTime EndDate { get; set; }

        [Required]
        public string OrganizerId { get; set; }

        [ForeignKey(nameof(OrganizerId))]
        public AppUser? Organizer { get; set; }

        public DateTime CreatedDate { get; set; } = DateTime.Now;

        public ICollection<Ticket>? Tickets { get; set; }
    }
}
