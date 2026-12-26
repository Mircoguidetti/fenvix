module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [3:0] x; logic [3:0] z;} s_t; s_t m[4]; logic [7:0] n[4];
always_ff @(posedge clk) begin m[i[1:0]].x<=a[3:0]; m[j[1:0]].z<=b[3:0]; m[i[1:0]].z[j[1:0]]<=b[7]; end
always_ff @(posedge clk) begin n[i[1:0]][7:4]=a[3:0]; n[j[1:0]][3:0]=b[3:0]; n[i[1:0]][j[1:0]]=b[7]; end
always_ff @(negedge clk) begin y<={m[0],m[1],m[2],m[3]}; r<={n[0],n[1],n[2],n[3]}; end

endmodule
