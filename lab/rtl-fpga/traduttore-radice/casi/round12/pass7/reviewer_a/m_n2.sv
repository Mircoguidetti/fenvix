module t(input clk, input a, output logic y);
 logic [1:0] lat; 
 always_latch if (!clk) lat[0] = a;
 always_latch if (clk) lat[1] = lat[0];
 assign y = lat[1];
endmodule
