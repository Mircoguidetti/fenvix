
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
localparam P = "AB"; assign o = (P == "AB") + (P != "ab") * 2; assign e = 3;
endmodule
