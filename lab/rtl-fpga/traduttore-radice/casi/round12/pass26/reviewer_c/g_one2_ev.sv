module g_one2_ev(input clk, input signed [7:0] s, input [7:0] a, output logic [7:0] q, w); localparam W = 1;
always @(posedge ((a ^ W'('1)) == 0)) q <= q + 1;
always @(posedge (a == 1)) w <= w + 1;
endmodule
