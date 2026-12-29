module dec(input logic clk, input logic [31:0] i, output logic [31:0] imm, output logic [3:0] alu, output logic [2:0] br, output logic rw, mr, mw, ill, sys, output logic [4:0] rd);
always_comb begin imm = '0; alu = 0; br = 3'b010; rw = 0; mr = 0; mw = 0; ill = 0; sys = 0; rd = i[11:7];
unique case (i[6:0]) 7'h37: begin imm = {i[31:12], 12'b0}; rw = 1; alu = 15; end 7'h6f: begin imm = {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0}; rw = 1; br = 3; end 7'h63: begin imm = {{20{i[31]}}, i[7], i[30:25], i[11:8], 1'b0}; br = i[14:12]; ill = i[14:13] == 2'b01; end
7'h03: begin imm = {{20{i[31]}}, i[31:20]}; rw = 1; mr = 1; ill = i[14:12] inside {3, 6, 7}; end 7'h23: begin imm = {{20{i[31]}}, i[31:25], i[11:7]}; mw = 1; ill = i[14:12] > 2; end
7'h13: begin imm = {{20{i[31]}}, i[31:20]}; rw = 1; alu = {1'b0, i[14:12]}; if (i[14:12] == 5) begin alu[3] = i[30]; ill = {i[31], i[29:25]} != 0; end else if (i[14:12] == 1) ill = i[31:25] != 0; end
7'h33: begin rw = 1; alu = {i[30], i[14:12]}; if (i[31:25] == 7'h20) ill = !(i[14:12] inside {0, 5}); else ill = i[31:25] != 0; end
7'h73: case (i) 32'h0000_0073, 32'h0010_0073: sys = 1; 32'h3020_0073: begin sys = 1; br = 7; end default: ill = i[14:12] == 0 || i[14:12] == 4; endcase
7'h0f: ; default: ill = 1; endcase if (ill) begin rw = 0; mw = 0; mr = 0; end if (rd == 0) rw = 0; end endmodule
