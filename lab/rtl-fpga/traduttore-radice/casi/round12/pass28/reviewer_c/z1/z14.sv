module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule













module z14(input clk, input signed [7:0] a, b, output logic signed [17:0] o); logic signed [15:0] p; always_ff @(posedge clk) begin p <= a * b; o <= o + p; if (a == -128) o <= -(18'(p) >>> 1); end endmodule






