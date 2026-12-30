module n3 (input logic clk, input logic [2:0] u, input logic [7:0] a, output logic [7:0] y, z); logic [2:0] uq; always_ff @(posedge clk) uq <= u;
 task automatic t(input logic [7:0] x, output logic [7:0] o); logic signed [7:0] p, q; p = x; o = '0; q = p + 1; if (uq == 1) o = q; else o = x + 1; endtask
 always @* begin y = '0; if (uq != 2) t(a, y); else y = a ^ {7'b0, uq[0]}; end
endmodule
module n3b (input logic clk, input logic [2:0] u, input logic [15:0] a, output logic [15:0] y); logic [2:0] uq; always_ff @(posedge clk) uq <= u;
 task automatic t(input logic [7:0] x, output logic [7:0] o, inout logic s); o = '0; case (uq) 1: o = x; 2: begin o = x + 1; s = 1; end default: o = x; endcase endtask
 always @* begin logic st; st = 0; y = '0; if (uq[2]) for (int i = 0; i < 2; i++) t(a[8*i +: 8], y[8*i +: 8], st); else y = a ^ {15'b0, uq[0]}; y[0] ^= st; end
endmodule
