module t(input logic clk, input logic [3:0] be, input logic we, re, input logic [6:0] wa, ra, input logic [31:0] d, output logic [31:0] q, q2);
 logic [31:0] m [0:99]; logic [6:0] rr;
 always_ff @(posedge clk) begin if (we) for (int i=0;i<4;i++) if (be[i]) m[wa][8*i+:8] <= d[8*i+:8]; if (re) q <= (we && wa==ra) ? d : m[ra]; rr <= ra; end
 assign q2 = m[rr];
endmodule
