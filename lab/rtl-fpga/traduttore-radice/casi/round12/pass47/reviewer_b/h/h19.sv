module h19(input logic clk, input logic [7:0] a, output logic [7:0] y); let mx(p, q) = p > q ? p : q; always_ff @(posedge clk) y <= mx(a, y); endmodule
