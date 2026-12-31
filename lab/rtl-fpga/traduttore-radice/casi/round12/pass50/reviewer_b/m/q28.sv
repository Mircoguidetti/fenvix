module q28(input logic clk, input logic [7:0] a, output logic [7:0] y); let mx(p, q) = p > q ? p : q; logic [7:0] m = 8'd0; always_ff @(posedge clk) m <= mx(m, a); assign y = m; endmodule
