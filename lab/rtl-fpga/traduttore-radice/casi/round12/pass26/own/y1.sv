//C clk=2
module y1(input clk, input [70:0] w, input signed [2:0] c, output logic [63:0] p); wire [2:0] n0 = 3'd2; localparam logic signed [0:7] v0 = 8'hfe; wire signed [31:0] v1; assign v1 = w >> c; assign p = v0[(1 - n0)] < (v0 / (v0[-1] & v1[39:32])); endmodule
