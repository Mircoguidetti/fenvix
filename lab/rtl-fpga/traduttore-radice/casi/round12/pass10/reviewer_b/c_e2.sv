module e2(input clk, input [3:0] wa, ra, input [31:0] d, input [3:0] be, input we, output logic [31:0] q1, q2, q3, input [3:0] a2, input we2, input [31:0] d2);
 reg [31:0] ram [0:15]; reg [31:0] r2 [0:15]; integer i; // dual write ports + read first / write first
 always @(posedge clk) begin for (i=0;i<4;i=i+1) if (we & be[i]) ram[wa][i*8 +: 8] <= d[i*8 +: 8]; q1 <= ram[ra]; end
 always @(posedge clk) begin if (we) r2[wa] <= d; if (we2) r2[a2] <= d2; end always @(posedge clk) begin q2 <= r2[ra]; if (we && wa==ra) q2<=d; end assign q3 = ram[wa] ^ r2[a2]; endmodule
