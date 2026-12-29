// shift line of 80 stages x 64 bits with wire first, variable taps
module mx5(input clk, input ce, input [63:0] d, input [6:0] tap, output logic [63:0] q);
 logic [63:0] l [0:80];
 always_comb l[0] = d;
 always_ff @(posedge clk) if (ce) for (int i=0;i<80;i++) l[i+1] <= l[i];
 assign q = tap<=80 ? l[tap] : '0;
endmodule
