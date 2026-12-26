// a counter of the writes that reach the end of a buffer: base and length are registers of the bus, or pins
module ring(input clk, input rst, input wv, input [31:0] wa, input [31:0] base, input [31:0] len, output logic wrap, output logic [15:0] laps, output logic [31:0] last);
 always_ff @(posedge clk) if(rst) begin wrap<=0; laps<=0; last<='0; end
  else begin wrap<=0; if(wv && wa == base + len) begin wrap<=1; laps<=laps+16'd1; last<=wa; end end
endmodule
