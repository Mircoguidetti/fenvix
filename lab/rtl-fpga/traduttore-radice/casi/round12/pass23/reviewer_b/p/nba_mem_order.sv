module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[8]; logic [7:0] n[8];
always @(posedge clk) begin m[i] <= a; m[j][3:0] <= b[3:0]; m[i][j] <= b[7]; end
always @(posedge clk) begin n[i] = a; n[j][3:0] = b[3:0]; n[i][j]=b[7]; end
always @(negedge clk) begin y <= {m[0],m[1],m[2],m[3],m[4],m[5],m[6],m[7]}; r <= {n[0],n[1],n[2],n[3],n[4],n[5],n[6],n[7]}; end

endmodule
