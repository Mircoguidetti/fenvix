
module t44(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; logic [15:0] d; always @(posedge clk) q <= d; always_comb begin d = q; case (n) 0: d = a; 1: d[7:0] = s; 2: d += 1; default: ; endcase end always @(posedge clk) case (n) 0: w <= a; 1: w[7:0] <= s; 2: w <= w + 1; endcase assign y = q; assign e = w;
endmodule
