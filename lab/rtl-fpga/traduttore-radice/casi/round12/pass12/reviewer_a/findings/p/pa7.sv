module pa7(input clk, rst, input [5:0] rs1, rs2, rd, input we, input [63:0] d, output [63:0] a, b, input [5:0] chk, output logic [63:0] busy);
 logic [63:0] rf [64]; always_ff @(posedge clk or posedge rst) if (rst) for (int i=0;i<64;i++) rf[i] <= 0; else if (we && rd != 0) rf[rd] <= d; assign a = rf[rs1]; assign b = rf[rs2]; always_ff @(posedge clk) if (rst) busy <= 0; else begin if (we) busy[rd] <= 0; busy[chk] <= 1; end
endmodule
