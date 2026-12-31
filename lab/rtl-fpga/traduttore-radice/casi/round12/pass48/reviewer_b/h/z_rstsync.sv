module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 logic [1:0] s; wire ar = rst_n & ~e[7]; always_ff @(posedge clk or negedge ar) if (!ar) s <= 0; else s <= {s[0],1'b1}; always_ff @(posedge clk or negedge s[1]) if (!s[1]) q <= 0; else q <= d; assign r = s;
endmodule
