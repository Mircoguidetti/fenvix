module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] lat [2];     // master and slave latches in an array
 always_latch if (!clk) lat[0] = a;
 always_latch if (clk) lat[1] = lat[0];
 assign y = lat[1];
endmodule
