module mshr(input logic clk, rst_n, alloc, done, input logic [1:0] ap, dp, input logic [7:0] tag, output logic busy, output logic [7:0] y);
 typedef struct packed {logic valid; logic [7:0] tag; logic [1:0] cnt;} e_t; e_t q [4], d [4];
 always_comb begin
  for (int i = 0; i < 4; i++)
   if (alloc && ap == i) begin d[i].valid = 1'b1; d[i].tag = tag; d[i].cnt = 2'd3; end
   else begin d[i].valid = q[i].valid; d[i].tag = q[i].tag; d[i].cnt = q[i].cnt; end
  if (done) begin d[dp].cnt = d[dp].cnt - 2'd1; if (d[dp].cnt == 0) d[dp].valid = 1'b0; end
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{default: '0}; else q <= d;
 assign busy = q[0].valid & q[1].valid & q[2].valid & q[3].valid; assign y = q[dp].tag;
endmodule
module mshr_ok(input logic clk, rst_n, alloc, done, input logic [1:0] ap, dp, input logic [7:0] tag, output logic busy, output logic [7:0] y);
 typedef struct packed {logic valid; logic [7:0] tag; logic [1:0] cnt;} e_t; e_t [3:0] q, d;
 always_comb begin
  for (int i = 0; i < 4; i++)
   if (alloc && ap == i) begin d[i].valid = 1'b1; d[i].tag = tag; d[i].cnt = 2'd3; end
   else begin d[i].valid = q[i].valid; d[i].tag = q[i].tag; d[i].cnt = q[i].cnt; end
  if (done) begin d[dp].cnt = d[dp].cnt - 2'd1; if (d[dp].cnt == 0) d[dp].valid = 1'b0; end
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else q <= d;
 assign busy = q[0].valid & q[1].valid & q[2].valid & q[3].valid; assign y = q[dp].tag;
endmodule
module mshr_c(input logic clk, rst_n, alloc, done, input logic [1:0] ap, dp, input logic [7:0] tag, output logic busy, output logic [7:0] y);
 typedef struct packed {logic valid; logic [7:0] tag; logic [1:0] cnt;} e_t; e_t q [4], d [4];
 always_comb begin
  for (int i = 0; i < 4; i++) begin
   if (alloc && ap == i) begin d[i].valid = 1'b1; d[i].tag = tag; d[i].cnt = 2'd3; end
   else begin d[i].valid = q[i].valid; d[i].tag = q[i].tag; d[i].cnt = q[i].cnt; end
   if (done && dp == i) begin d[i].cnt = d[i].cnt - 2'd1; if (d[i].cnt == 0) d[i].valid = 1'b0; end end
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{default: '0}; else q <= d;
 assign busy = q[0].valid & q[1].valid & q[2].valid & q[3].valid; assign y = q[dp].tag;
endmodule
