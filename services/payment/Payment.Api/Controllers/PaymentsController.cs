using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Payment.Infrastructure.Models;
using Payment.Infrastructure;
using System.ComponentModel.DataAnnotations;

namespace Payment.Api.Controllers
{
    [ApiController]
    [Route("api/v1/[controller]")]
    public class PaymentsController : ControllerBase
    {
        private readonly PaymentContext _context;
        private readonly ILogger<PaymentsController> _logger;

        public PaymentsController(PaymentContext context, ILogger<PaymentsController> logger)
        {
            _context = context;
            _logger = logger;
        }

        [HttpGet("internal/health")]
        public IActionResult Health()
        {
            return Ok(new { status = "ok", timestamp = DateTime.UtcNow });
        }

        [HttpPost]
        public async Task<ActionResult<PaymentTransaction>> CreatePayment([FromBody] CreatePaymentRequest request)
        {
            try
            {
                var transaction = new PaymentTransaction
                {
                    Id = Guid.NewGuid().ToString(),
                    OrderId = request.OrderId,
                    Amount = request.Amount,
                    Currency = request.Currency ?? "USD",
                    Status = PaymentStatus.Pending,
                    PaymentMethod = request.PaymentMethod,
                    CreatedAt = DateTime.UtcNow,
                    UpdatedAt = DateTime.UtcNow
                };

                _context.PaymentTransactions.Add(transaction);
                await _context.SaveChangesAsync();

                // Simulate payment processing
                await ProcessPaymentAsync(transaction);

                return CreatedAtAction(nameof(GetPayment), new { id = transaction.Id }, transaction);
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Error creating payment");
                return StatusCode(500, new { error = "Failed to create payment" });
            }
        }

        [HttpGet("{id}")]
        public async Task<ActionResult<PaymentTransaction>> GetPayment(string id)
        {
            var transaction = await _context.PaymentTransactions.FindAsync(id);
            if (transaction == null)
            {
                return NotFound(new { error = "Payment not found" });
            }

            return transaction;
        }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<PaymentTransaction>>> GetPayments(
            [FromQuery] string? orderId = null,
            [FromQuery] PaymentStatus? status = null)
        {
            var query = _context.PaymentTransactions.AsQueryable();

            if (!string.IsNullOrEmpty(orderId))
            {
                query = query.Where(p => p.OrderId == orderId);
            }

            if (status.HasValue)
            {
                query = query.Where(p => p.Status == status.Value);
            }

            var transactions = await query.OrderByDescending(p => p.CreatedAt).ToListAsync();
            return transactions;
        }

        [HttpPost("{id}/capture")]
        public async Task<ActionResult<PaymentTransaction>> CapturePayment(string id)
        {
            var transaction = await _context.PaymentTransactions.FindAsync(id);
            if (transaction == null)
            {
                return NotFound(new { error = "Payment not found" });
            }

            if (transaction.Status != PaymentStatus.Pending)
            {
                return BadRequest(new { error = "Payment cannot be captured" });
            }

            transaction.Status = PaymentStatus.Completed;
            transaction.UpdatedAt = DateTime.UtcNow;
            transaction.CompletedAt = DateTime.UtcNow;

            await _context.SaveChangesAsync();

            return transaction;
        }

        [HttpPost("{id}/refund")]
        public async Task<ActionResult<PaymentTransaction>> RefundPayment(string id, [FromBody] RefundRequest request)
        {
            var transaction = await _context.PaymentTransactions.FindAsync(id);
            if (transaction == null)
            {
                return NotFound(new { error = "Payment not found" });
            }

            if (transaction.Status != PaymentStatus.Completed)
            {
                return BadRequest(new { error = "Payment cannot be refunded" });
            }

            var refundAmount = request.Amount ?? transaction.Amount;
            if (refundAmount > transaction.Amount)
            {
                return BadRequest(new { error = "Refund amount cannot exceed payment amount" });
            }

            transaction.Status = PaymentStatus.Refunded;
            transaction.UpdatedAt = DateTime.UtcNow;
            transaction.RefundedAt = DateTime.UtcNow;
            transaction.RefundAmount = refundAmount;

            await _context.SaveChangesAsync();

            return transaction;
        }

        private async Task ProcessPaymentAsync(PaymentTransaction transaction)
        {
            // Simulate payment processing delay
            await Task.Delay(1000);

            // Simulate payment success/failure
            var random = new Random();
            if (random.NextDouble() > 0.1) // 90% success rate
            {
                transaction.Status = PaymentStatus.Completed;
                transaction.CompletedAt = DateTime.UtcNow;
            }
            else
            {
                transaction.Status = PaymentStatus.Failed;
                transaction.FailedAt = DateTime.UtcNow;
                transaction.FailureReason = "Payment declined by bank";
            }

            transaction.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();
        }
    }
}
