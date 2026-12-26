
module t30(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; always_ff @(posedge clk) if (rst) q <= '0; else case (n) 0: q <= a; 1, 2: q <= q + 1; 3: ; default: q <= ~q; endcase always_ff @(posedge clk) if (rst) w <= 0; else if (n == 0) w <= a; else if (n < 3) w <= w + 1; else if (n > 3) w <= ~w; assign y = q; assign e = w;
endmodule
