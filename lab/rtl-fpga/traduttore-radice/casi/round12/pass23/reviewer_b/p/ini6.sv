module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[4][2]; initial foreach(m[p,q]) m[p][q]=p*16+q; always_ff @(posedge clk) m[i[1:0]][j[0]]<=a; assign y=m[b[1:0]][b[2]]; logic [7:0] n[8]; initial begin for(int k=0;k<8;k++) n[k]={2'd0,k[2:1],3'd0,k[0]}; end always_ff @(posedge clk) n[{i[1:0],j[0]}]<=a; assign r=n[{b[1:0],b[2]}];

endmodule
