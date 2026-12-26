module aa(input clk, input we, input [3:0] be, input [4:0] wa, ra, input [31:0] wd, output logic [31:0] rd, output [31:0] rc);
logic [3:0][7:0] ram [32]; always_ff @(posedge clk) begin if (we) for (int i = 0; i < 4; i++) if (be[i]) ram[wa][i] <= wd[8*i +: 8]; rd <= ram[ra]; end assign rc = ram[ra];
endmodule
