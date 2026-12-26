module k1(input clk, input [7:0] d, output logic [7:0] q, r, s, output logic [3:0] c);
logic [7:0] a = 8'h3; logic [7:0] b; initial b = a + 1; always_ff @(posedge clk) begin a <= d; b <= a; q <= b; end
always_ff @(negedge clk) r <= q ^ a; logic ck2; assign ck2 = clk & c[1]; always_ff @(posedge ck2) s <= d; always_ff @(posedge clk) c <= c + 1;
endmodule
