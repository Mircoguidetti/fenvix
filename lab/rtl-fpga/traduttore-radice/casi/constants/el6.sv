module el6(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
localparam P = 65'h1_0000_0000_0000_0003; localparam [70:0] Q = -1; localparam R = "hi"; always @(posedge clk) q <= d + P + Q[70:66] + R;
endmodule
