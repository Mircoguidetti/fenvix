// t - clk=2
`define OP_R 7'b0110011
module t(input clk, input [31:0] ir, output reg [31:0] imm, output reg [5:0] aluop, output reg ill, output [4:0] rs1, rs2, rd);
 assign {rs2,rs1,rd}={ir[24:20],ir[19:15],ir[11:7]};
 always @* begin imm=32'bx; aluop=0; ill=0; casez(ir[6:0]) 7'b00?0011: imm={{20{ir[31]}},ir[31:20]}; 7'b0100011: imm={{20{ir[31]}},ir[31:25],ir[11:7]}; 7'b1100011: imm={{19{ir[31]}},ir[31],ir[7],ir[30:25],ir[11:8],1'b0}; 7'b0?10111: imm={ir[31:12],12'b0}; 7'b1101111: imm={{11{ir[31]}},ir[31],ir[19:12],ir[20],ir[30:21],1'b0}; `OP_R: imm=0; default: begin imm=0; ill=1; end endcase
  casex({ir[30],ir[14:12],ir[6:0]}) 11'b0_000_0110011: aluop=1; 11'b1_000_0110011: aluop=2; 11'bx_111_0x10011: aluop=3; 11'bx_110_0x10011: aluop=4; 11'b0_101_0x10011: aluop=5; 11'b1_101_0x10011: aluop=6; 11'bx_x1x_0010011: aluop=7; default: aluop=6'h3f; endcase end
endmodule
