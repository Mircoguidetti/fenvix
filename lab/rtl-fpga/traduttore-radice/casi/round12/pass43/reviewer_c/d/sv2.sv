// union, streaming, inside, type params, let, nested functions, chandle-free asserts, bind
package tp; 
 typedef struct packed { logic [7:0] e; logic [22:0] m; } mag_t;
 typedef struct packed { logic s; mag_t g; } fp32_t;
 typedef union packed { logic [31:0] raw; fp32_t f; logic [3:0][7:0] b; logic signed [1:0][15:0] h; } word_u;
 typedef enum logic [2:0] {OP_BSWAP, OP_BREV, OP_NEG, OP_CLASS, OP_HADD, OP_SAT, OP_PACK, OP_NOP} op_t;
 class dummy; endclass
endpackage
module fifo_t #(parameter type T = logic [7:0], parameter int D = 4, localparam int A = $clog2(D)) (input logic clk, rst_n, input T d, input logic push, pop, output T q, output logic [A:0] used);
 T m [D]; logic [A-1:0] w, r;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= '0; r <= '0; used <= '0; end else begin
  if (push && used != D) begin m[w] <= d; w <= (w == A'(D-1)) ? '0 : w + 1'b1; end
  if (pop && used != 0) r <= (r == A'(D-1)) ? '0 : r + 1'b1;
  used <= used + (A+1)'(push && used != D) - (A+1)'(pop && used != 0); end
 assign q = m[r];
 a_ovf: assert property (@(posedge clk) disable iff (!rst_n) used <= D) else $error("ovf");
 c_full: cover property (@(posedge clk) used == D);
endmodule
module sv2 import tp::*; (input logic clk, rst_n, input logic v, input logic [2:0] op, input logic [31:0] a, b, input logic pop, output logic [31:0] y, output logic [2:0] cls, output logic [2:0] lvl, output logic [3:0] kind);
 typedef struct packed { op_t op; word_u a, b; } req_t; req_t rq_i, rq; 
 let maxu(x, y) = (x > y) ? x : y;
 assign rq_i = '{op: op_t'(op), a: a, b: b};
 logic [2:0] used;
 fifo_t #(.T(req_t), .D(6)) u_q (.clk, .rst_n, .d(rq_i), .push(v), .pop, .q(rq), .used(used));
 word_u r; logic [2:0] c;
 function automatic logic [2:0] classify(fp32_t f);
  unique case (1'b1)
   f.g.e == 0 && f.g.m == 0: return 3'd0;
   f.g.e == 0: return 3'd1;
   f.g.e == '1 && f.g.m == 0: return 3'd2;
   f.g.e == '1: return f.g.m[22] ? 3'd3 : 3'd4;
   default: return 3'd5;
  endcase
 endfunction
 always_comb begin
  r = '0; c = classify(rq.a.f);
  case (rq.op) inside
   OP_BSWAP: r = {<<8{rq.a}};
   OP_BREV: r = {<<{rq.a.raw}};
   OP_NEG: begin r.f = rq.a.f; r.f.s ^= 1'b1; end
   OP_CLASS: r.raw = 32'(c) << rq.b.b[0][4:0];
   OP_HADD: foreach (r.h[i]) r.h[i] = rq.a.h[i] + rq.b.h[i];
   OP_SAT: for (int i = 0; i < 2; i++) r.h[i] = (rq.a.h[i] > 16'sd127) ? 16'sd127 : (rq.a.h[i] < -16'sd128) ? -16'sd128 : rq.a.h[i];
   [OP_PACK:OP_NOP]: {>>16{r}} = {rq.b.h[0], rq.a.h[1]};
  endcase
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin y <= '0; cls <= '0; kind <= '0; end else begin y <= r.raw; cls <= c;
  kind[0] <= rq.a.raw[7:0] inside {[8'h10:8'h1f], 8'h55, 8'hA?}; kind[1] <= rq.a.raw ==? 32'b????????????????00000000???????1; kind[2] <= (rq.b.raw == rq.a.raw); kind[3] <= maxu(rq.a.b[0], rq.b.b[0]) > 8'h80; end
 assign lvl = used;
endmodule
