module c04(input logic clk, input logic sel, input logic [3:0] d, output logic [3:0] q, output logic ck); logic tst; assign ck = sel ? ~clk : clk; always_ff @(posedge ck) q <= d;
endmodule
