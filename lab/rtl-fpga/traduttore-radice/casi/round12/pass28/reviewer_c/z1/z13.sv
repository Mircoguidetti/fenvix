module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule












module z13(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] m [0:15]; logic [3:0] p; always_ff @(posedge clk) begin p <= p + 1'b1; m[p] <= a; if (a[0]) m[p + 4'd1] <= ~a; end always_ff @(posedge clk) o <= m[p - 4'd2]; endmodule







