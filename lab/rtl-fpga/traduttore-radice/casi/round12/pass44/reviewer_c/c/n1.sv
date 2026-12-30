typedef struct packed {logic [1:0] op; logic s;} u_t;
module n1 (input logic clk, input u_t u, input logic [7:0] a, output logic [7:0] y); u_t uq; always_ff @(posedge clk) uq <= u;
 task automatic t(input logic [7:0] x, output logic [7:0] o); o = '0; if (uq.op == 1) o = uq.s ? x : ~x; else o = x + 1; endtask
 always @* begin y = '0; if (uq.op != 2) t(a, y); else y = a ^ {7'b0, uq.s}; end endmodule
module n1b (input logic clk, input logic [2:0] u, input logic [7:0] a, output logic [7:0] y); logic [2:0] uq; always_ff @(posedge clk) uq <= u;
 task automatic t(input logic [7:0] x, output logic [7:0] o); o = '0; if (uq == 1) o = x; else o = x + 1; endtask
 always @* begin y = '0; if (uq != 2) t(a, y); else y = a ^ {7'b0, uq[0]}; end endmodule
module n2 (input logic clk, input logic [31:0] d, input logic [5:0] s, output logic [31:0] q);
  function automatic logic [5:0] pos(int k); int n; pos = '0; n = 0;
    for (int i = 1; i < 64; i++) if ((i & (i-1)) != 0) begin if (n == k) begin pos = 6'(i); break; end n++; end endfunction
  logic [31:0] c; always_comb for (int k = 0; k < 32; k++) c[k] = d[k] ^ (s == pos(k)); always_ff @(posedge clk) q <= c; endmodule
