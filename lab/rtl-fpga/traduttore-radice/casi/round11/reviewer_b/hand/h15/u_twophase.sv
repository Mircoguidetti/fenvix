//C phi1=4,phi2=4@1
module u_twophase(input phi1, input phi2, input [7:0] d, output reg [7:0] m, output reg [7:0] s); always_latch if (phi1) m = d; always_latch if (phi2) s = m + 8'd1; endmodule
