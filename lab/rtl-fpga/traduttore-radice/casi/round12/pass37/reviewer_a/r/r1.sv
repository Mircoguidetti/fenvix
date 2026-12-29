module core(input logic clk,rst_n,en, input logic [2:0] op, input logic [7:0] a,b, input logic [1:0] ra,wa, input logic we, output logic [7:0] q, output logic [7:0] acc, output logic z);
 /*verilator no_inline_module*/
 logic [7:0] rf [4]; logic [7:0] x,r; logic l; assign x=rf[ra];
 always_comb case(op) 0:r=x+a; 1:r=x-a; 2:r=x&b; 3:r=x|b; 4:r=x^a; 5:r=8'($signed(x)>>>a[2:0]); 6:r=x<b?b:x; default:r=a*b; endcase
 always_ff @(posedge clk) if (we) rf[wa]<=r; always_ff @(posedge clk or negedge rst_n) if(!rst_n) acc<=8'h11; else if(en) acc<=acc+r;
 always_latch if (!clk) l<=en; assign z=l&&acc==0; always_ff @(negedge clk) q<=x^r;
endmodule
module r1(input logic clk,ck2,rst_n, input logic [2:0] en, input logic [2:0] op, input logic [2:0][7:0] a,b, input logic [1:0] ra,wa, input logic [2:0] we, output logic [2:0][7:0] q,acc, output logic [2:0] z);
 core c0(clk,rst_n,en[0],op,a[0],b[0],ra,wa,we[0],q[0],acc[0],z[0]); core c1(clk,rst_n,en[1],op,a[1],acc[0],ra,wa,we[1],q[1],acc[1],z[1]); core c2(ck2,rst_n,en[2],op,a[2],b[2],ra,wa,we[2],q[2],acc[2],z[2]);
endmodule
