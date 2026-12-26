
module t56(input clk, input  rst, input [15:0] a, input signed [7:0] s, input [3:0] i, input [2:0] n, input signed [3:0] m, input  c, output logic [15:0] y, output logic [15:0] e);
logic [15:0] q, w; default clocking @(posedge clk); endclocking always_ff @(posedge clk) q <= $past(a, 3) + $past(s); logic [15:0] p1, p2, p3; logic signed [7:0] s1; always_ff @(posedge clk) begin p1 <= a; p2 <= p1; p3 <= p2; s1 <= s; w <= p3 + {8'b0, s1}; end assign y = q; assign e = w;
endmodule
