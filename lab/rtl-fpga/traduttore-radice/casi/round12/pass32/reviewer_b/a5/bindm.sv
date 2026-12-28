module chk(input clk, input [3:0] q, output logic bad); initial bad=0; always_ff @(posedge clk) if(q==4'hd) bad<=1; assert property(@(posedge clk) q!=5 |-> 1); endmodule
module core1(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) q<=q+d; endmodule
bind core1 chk c0(.clk,.q,.bad());
module bindm(input clk, input [3:0] d, output [3:0] q); core1 u(.*); endmodule
