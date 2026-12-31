module tb; logic clk=0, en=1, p=0, q=0; logic [3:0] a,b,y,z; logic [1:0] u; int n9=0, n2=0;
jq09 x(.clk, .en, .u, .a, .b, .y); k2 w(.clk, .a, .b, .u, .p, .q, .z);
initial begin for (int k=0;k<1024;k++) begin {u,a,b}=k; #1; if (y !== (a > b ? 4'((4'(a+4'd1)) ^ b) : a)) n9++; if (z !== (u != 2 ? b : a)) n2++; end $display("values different from the standard: jq09 %0d, k2 %0d of 1024", n9, n2); end endmodule
