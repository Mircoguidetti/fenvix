module ring2(input clk, input rst, input wv, input cfg, input [31:0] nb, input [31:0] nl, output logic irq, output logic [31:0] ptr, output logic [15:0] laps);
 logic [31:0] base, len; 
 always_ff @(posedge clk) if(rst) begin base<='0; len<='0; ptr<='0; laps<='0; irq<=0; end
  else if(cfg) begin base<=nb; len<=nl; ptr<=nb; irq<=0; end
  else if(wv) begin if(ptr == base + len) begin ptr<=base; laps<=laps+16'd1; irq<=1; end else ptr<=ptr ^ 32'h1; end
endmodule
