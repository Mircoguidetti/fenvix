// table of flip-flops with the write decoded inside the loop
module v1_4096 #(parameter N=4096)(input clk, rst, we, input [$clog2(N)-1:0] wa, ra, input [7:0] d, output logic [7:0] q);
 logic [7:0] t [N];
 always_ff @(posedge clk) for (int i=0;i<N;i++) if (rst) t[i]<='0; else if (we && wa==i) t[i]<=d;
 assign q=t[ra];
endmodule
