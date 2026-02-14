using Eventix.Data;
using Eventix.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using static Eventix.Models.Order;

namespace Eventix.Controllers
{
    [Authorize]
    public class OrdersController : Controller
    {
        private readonly ApplicationDbContext _context;

        public OrdersController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Orders
        public async Task<IActionResult> Index()
        {
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var isAdmin = User.IsInRole("Admin");

            IQueryable<Order> ordersQuery;

            if (isAdmin)
            {
                // Admin sees all orders
                ordersQuery = _context.Orders
                    .Include(o => o.User)
                    .Include(o => o.OrderItems)
                        .ThenInclude(oi => oi.Ticket)
                            .ThenInclude(t => t.Event);
            }
            else
            {
                // Regular users see only their orders
                ordersQuery = _context.Orders
                    .Where(o => o.UserId == userId)
                    .Include(o => o.OrderItems)
                        .ThenInclude(oi => oi.Ticket)
                            .ThenInclude(t => t.Event);
            }

            var orders = await ordersQuery
                .OrderByDescending(o => o.CreatedAt)
                .ToListAsync();

            ViewBag.IsAdmin = isAdmin;
            return View(orders);
        }

        // GET: Orders/Details/5
        public async Task<IActionResult> Details(int? id)
        {
            if (id == null) return NotFound();

            var order = await _context.Orders
                .Include(o => o.User)
                .Include(o => o.OrderItems)
                    .ThenInclude(oi => oi.Ticket)
                        .ThenInclude(t => t.Event)
                .FirstOrDefaultAsync(o => o.Id == id);

            if (order == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (order.UserId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to view this order.";
                return RedirectToAction(nameof(Index));
            }

            return View(order);
        }

        // GET: Orders/Create?ticketId=5&quantity=2
        public async Task<IActionResult> Create(int? ticketId, int quantity = 1)
        {
            if (ticketId == null)
            {
                TempData["Error"] = "Ticket ID is required.";
                return RedirectToAction("Index", "Events");
            }

            var ticket = await _context.Tickets
                .Include(t => t.Event)
                .FirstOrDefaultAsync(t => t.Id == ticketId);

            if (ticket == null)
            {
                TempData["Error"] = "Ticket not found.";
                return RedirectToAction("Index", "Events");
            }

            if (quantity > ticket.Quantity)
            {
                TempData["Error"] = $"Only {ticket.Quantity} tickets available.";
                return RedirectToAction("Details", "Events", new { id = ticket.EventId });
            }

            ViewBag.Ticket = ticket;
            ViewBag.Quantity = quantity;
            ViewBag.Subtotal = ticket.Price * quantity;

            return View();
        }

        // POST: Orders/Create
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create(int ticketId, int quantity)
        {
            var ticket = await _context.Tickets
                .Include(t => t.Event)
                .FirstOrDefaultAsync(t => t.Id == ticketId);

            if (ticket == null)
            {
                TempData["Error"] = "Ticket not found.";
                return RedirectToAction("Index", "Events");
            }

            if (quantity > ticket.Quantity)
            {
                TempData["Error"] = $"Only {ticket.Quantity} tickets available.";
                return RedirectToAction("Details", "Events", new { id = ticket.EventId });
            }

            // Create order
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            var order = new Order
            {
                UserId = userId,
                CreatedAt = DateTime.Now,
                Status = OrderStatus.Pending,
                TotalPrice = ticket.Price * quantity
            };

            _context.Orders.Add(order);
            await _context.SaveChangesAsync();

            // Create order item
            var orderItem = new OrderItem
            {
                OrderId = order.Id,
                TicketId = ticketId,
                Quantity = quantity,
                Price = ticket.Price
            };

            _context.OrderItems.Add(orderItem);

            // Update ticket quantity
            ticket.Quantity -= quantity;
            _context.Update(ticket);

            await _context.SaveChangesAsync();

            TempData["Success"] = "Order created successfully!";
            return RedirectToAction(nameof(Details), new { id = order.Id });
        }

        // POST: Orders/UpdateStatus/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> UpdateStatus(int id, OrderStatus status)
        {
            var order = await _context.Orders.FindAsync(id);
            if (order == null) return NotFound();

            order.Status = status;
            _context.Update(order);
            await _context.SaveChangesAsync();

            TempData["Success"] = $"Order status updated to {status}.";
            return RedirectToAction(nameof(Details), new { id });
        }

        // POST: Orders/Cancel/5
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Cancel(int id)
        {
            var order = await _context.Orders
                .Include(o => o.OrderItems)
                    .ThenInclude(oi => oi.Ticket)
                .FirstOrDefaultAsync(o => o.Id == id);

            if (order == null) return NotFound();

            // Check authorization
            var userId = User.FindFirstValue(ClaimTypes.NameIdentifier);
            if (order.UserId != userId && !User.IsInRole("Admin"))
            {
                TempData["Error"] = "You are not authorized to cancel this order.";
                return RedirectToAction(nameof(Index));
            }

            // Can only cancel pending orders
            if (order.Status != OrderStatus.Pending)
            {
                TempData["Error"] = "Only pending orders can be cancelled.";
                return RedirectToAction(nameof(Details), new { id });
            }

            // Restore ticket quantities
            foreach (var item in order.OrderItems)
            {
                item.Ticket.Quantity += item.Quantity;
                _context.Update(item.Ticket);
            }

            order.Status = OrderStatus.Cancelled;
            _context.Update(order);
            await _context.SaveChangesAsync();

            TempData["Success"] = "Order cancelled successfully. Tickets have been returned to inventory.";
            return RedirectToAction(nameof(Details), new { id });
        }
    }
}