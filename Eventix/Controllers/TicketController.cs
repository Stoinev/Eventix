using Eventix.Data;
using Eventix.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace Eventix.Controllers
{
    [Authorize]
    public class TicketsController : Controller
    {
        private readonly ApplicationDbContext _context;

        public TicketsController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Tickets?eventId=5
        public async Task<IActionResult> Index(int? eventId)
        {
            if (eventId == null)
            {
                return RedirectToAction("Index", "Events");
            }

            var @event = await _context.Events
                .Include(e => e.Organizer)
                .FirstOrDefaultAsync(e => e.Id == eventId);

            if (@event == null)
            {
                TempData["Error"] = "Event not found.";
                return RedirectToAction("Index", "Events");
            }

            ViewBag.Event = @event;
            ViewBag.EventId = eventId;

            var tickets = await _context.Tickets
                .Where(t => t.EventId == eventId)
                .OrderBy(t => t.Price)
                .ToListAsync();

            return View(tickets);
        }

        // GET: Tickets/Details/5
        public async Task<IActionResult> Details(int? id)
        {
            if (id == null) return NotFound();

            var ticket = await _context.Tickets
                .Include(t => t.Event)
                .ThenInclude(e => e.Organizer)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (ticket == null) return NotFound();

            return View(ticket);
        }

        // GET: Tickets/Create?eventId=5
        public async Task<IActionResult> Create(int? eventId)
        {
            if (eventId == null)
            {
                TempData["Error"] = "Event ID is required.";
                return RedirectToAction("Index", "Events");
            }

            var @event = await _context.Events.FindAsync(eventId);
            if (@event == null)
            {
                TempData["Error"] = "Event not found.";
                return RedirectToAction("Index", "Events");
            }

            // Check if current user is the organizer
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (@event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to create tickets for this event.";
                return RedirectToAction("Index", "Events");
            }

            ViewBag.Event = @event;
            ViewBag.EventId = eventId;

            return View(new Ticket { EventId = eventId.Value });
        }

        // POST: Tickets/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(Ticket ticket)
        {
            ModelState.Remove("Event");

            if (ModelState.IsValid)
            {
                var @event = await _context.Events.FindAsync(ticket.EventId);
                if (@event == null)
                {
                    TempData["Error"] = "Event not found.";
                    return RedirectToAction("Index", "Events");
                }

                // Check authorization
                var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                if (@event.OrganizerId != userId && !User.IsInRole("Admin"))
                {
                    TempData["Error"] = "You are not authorized to create tickets for this event.";
                    return RedirectToAction("Index", "Events");
                }

                ticket.CreatedDate = DateTime.Now;
                _context.Add(ticket);
                await _context.SaveChangesAsync();

                TempData["Success"] = "Ticket created successfully!";
                return RedirectToAction(nameof(Index), new { eventId = ticket.EventId });
            }

            ViewBag.Event = await _context.Events.FindAsync(ticket.EventId);
            ViewBag.EventId = ticket.EventId;
            return View(ticket);
        }

        // GET: Tickets/Edit/5
        public async Task<IActionResult> Edit(int? id)
        {
            if (id == null) return NotFound();

            var ticket = await _context.Tickets
                .Include(t => t.Event)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (ticket == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (ticket.Event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to edit this ticket.";
                return RedirectToAction(nameof(Index), new { eventId = ticket.EventId });
            }

            ViewBag.Event = ticket.Event;
            ViewBag.EventId = ticket.EventId;

            return View(ticket);
        }

        // POST: Tickets/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(int id, Ticket ticket)
        {
            if (id != ticket.Id) return NotFound();

            ModelState.Remove("Event");

            if (ModelState.IsValid)
            {
                try
                {
                    var originalTicket = await _context.Tickets
                        .Include(t => t.Event)
                        .AsNoTracking()
                        .FirstOrDefaultAsync(t => t.Id == id);

                    if (originalTicket == null) return NotFound();

                    // Check authorization
                    var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                    if (originalTicket.Event.OrganizerId != userId && !User.IsInRole("Admin"))
                    {
                        TempData["Error"] = "You are not authorized to edit this ticket.";
                        return RedirectToAction(nameof(Index), new { eventId = ticket.EventId });
                    }

                    // Preserve original values
                    ticket.EventId = originalTicket.EventId;
                    ticket.CreatedDate = originalTicket.CreatedDate;

                    _context.Update(ticket);
                    await _context.SaveChangesAsync();

                    TempData["Success"] = "Ticket updated successfully!";
                }
                catch (DbUpdateConcurrencyException)
                {
                    if (!TicketExists(ticket.Id)) return NotFound();
                    else throw;
                }
                return RedirectToAction(nameof(Index), new { eventId = ticket.EventId });
            }

            ViewBag.Event = await _context.Events.FindAsync(ticket.EventId);
            ViewBag.EventId = ticket.EventId;
            return View(ticket);
        }

        // GET: Tickets/Delete/5
        public async Task<IActionResult> Delete(int? id)
        {
            if (id == null) return NotFound();

            var ticket = await _context.Tickets
                .Include(t => t.Event)
                .ThenInclude(e => e.Organizer)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (ticket == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (ticket.Event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to delete this ticket.";
                return RedirectToAction(nameof(Index), new { eventId = ticket.EventId });
            }

            return View(ticket);
        }

        // POST: Tickets/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> DeleteConfirmed(int id)
        {
            var ticket = await _context.Tickets
                .Include(t => t.Event)
                .FirstOrDefaultAsync(t => t.Id == id);

            if (ticket == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (ticket.Event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to delete this ticket.";
                return RedirectToAction(nameof(Index), new { eventId = ticket.EventId });
            }

            var eventId = ticket.EventId;

            _context.Tickets.Remove(ticket);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Ticket deleted successfully!";
            return RedirectToAction(nameof(Index), new { eventId = eventId });
        }

        private bool TicketExists(int id)
        {
            return _context.Tickets.Any(t => t.Id == id);
        }
    }
}