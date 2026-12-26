// pz7 const func with casez, break, output
module t(input [7:0] a, output [15:0] g, h); function automatic int f(input logic [7:0] x); int n; n = 0; foreach (x[i]) begin if (!x[i]) continue; casez (x[i -: 1]) 1'b1: n += i; endcase if (n > 9) break; end return n; endfunction localparam P = f(8'b1010_0110); assign g = P + a; assign h = a + 12; endmodule
