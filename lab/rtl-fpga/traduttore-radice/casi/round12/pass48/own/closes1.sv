module h1(input clk, input en, input f, output reg q, output reg v);
logic l0 = 1;
always_ff @(negedge en) v <= f;
always_latch if (en ^ clk) l0 = f;
always_ff @(negedge clk) q <= l0;
endmodule
