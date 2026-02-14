using Eventix.Data;
using Eventix.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;

namespace Eventix.Controllers
{
    [Authorize]
    public class EventsController : Controller
    {
        private readonly ApplicationDbContext _context;

        public EventsController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Events
        public async Task<IActionResult> Index()
        {
            var events = await _context.Events
                .Include(e => e.Organizer)
                .OrderByDescending(e => e.CreatedDate)
                .ToListAsync();

            return View(events);
        }

        // GET: Events/Details/5
        public async Task<IActionResult> Details(int? id)
        {
            if (id == null) return NotFound();

            var @event = await _context.Events
                .Include(e => e.Organizer)
                .Include(e => e.Tickets)
                .FirstOrDefaultAsync(e => e.Id == id);

            if (@event == null) return NotFound();

            return View(@event);
        }

        // GET: Events/Create
        public IActionResult Create()
        {
            return View();
        }

        // POST: Events/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(Event @event)
        {
            // Remove Organizer from ModelState validation
            ModelState.Remove("Organizer");
            ModelState.Remove("OrganizerId");

            if (ModelState.IsValid)
            {
                // Get the current user's ID
                var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                @event.OrganizerId = userId;
                @event.CreatedDate = DateTime.Now;

                _context.Add(@event);
                await _context.SaveChangesAsync();

                TempData["Success"] = "Event created successfully!";
                return RedirectToAction(nameof(Index));
            }

            return View(@event);
        }

        // GET: Events/Edit/5
        public async Task<IActionResult> Edit(int? id)
        {
            if (id == null) return NotFound();

            var @event = await _context.Events.FindAsync(id);
            if (@event == null) return NotFound();

            // Check if current user is organizer
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (@event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to edit this event.";
                return RedirectToAction(nameof(Index));
            }

            return View(@event);
        }

        // POST: Events/Edit/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(int id, Event @event)
        {
            if (id != @event.Id) return NotFound();

            // Remove from validation
            ModelState.Remove("Organizer");
            ModelState.Remove("OrganizerId");

            if (ModelState.IsValid)
            {
                try
                {
                    var originalEvent = await _context.Events.AsNoTracking()
                        .FirstOrDefaultAsync(e => e.Id == id);

                    if (originalEvent == null) return NotFound();

                    // Check authorization
                    var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
                    if (originalEvent.OrganizerId != userId && !User.IsInRole("Admin"))
                    {
                        TempData["Error"] = "You are not authorized to edit this event.";
                        return RedirectToAction(nameof(Index));
                    }

                    // Preserve original values
                    @event.OrganizerId = originalEvent.OrganizerId;
                    @event.CreatedDate = originalEvent.CreatedDate;

                    _context.Update(@event);
                    await _context.SaveChangesAsync();

                    TempData["Success"] = "Event updated successfully!";
                }
                catch (DbUpdateConcurrencyException)
                {
                    if (!EventExists(@event.Id)) return NotFound();
                    else throw;
                }
                return RedirectToAction(nameof(Index));
            }
            return View(@event);
        }

        // GET: Events/Delete/5
        public async Task<IActionResult> Delete(int? id)
        {
            if (id == null) return NotFound();

            var @event = await _context.Events
                .Include(e => e.Organizer)
                .FirstOrDefaultAsync(e => e.Id == id);

            if (@event == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (@event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to delete this event.";
                return RedirectToAction(nameof(Index));
            }

            return View(@event);
        }

        // POST: Events/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> DeleteConfirmed(int id)
        {
            var @event = await _context.Events.FindAsync(id);
            if (@event == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (@event.OrganizerId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to delete this event.";
                return RedirectToAction(nameof(Index));
            }

            _context.Events.Remove(@event);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Event deleted successfully!";
            return RedirectToAction(nameof(Index));
        }

        private bool EventExists(int id)
        {
            return _context.Events.Any(e => e.Id == id);
        }
    }
}