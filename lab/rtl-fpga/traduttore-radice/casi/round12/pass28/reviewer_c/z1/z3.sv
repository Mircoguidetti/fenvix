module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule


module z3(input clk, input [15:0] a, output [15:0] o); struct packed {logic [0:3] x; logic [3:0] y; logic signed [0:7] z;} s; always_ff @(posedge clk) begin s.x[1:2] <= a[1:0]; s.y[a[1:0]] <= a[2]; s.z[a[5:3]] <= a[6]; s.z[7] <= ^s.x; end assign o = s; endmodule

















