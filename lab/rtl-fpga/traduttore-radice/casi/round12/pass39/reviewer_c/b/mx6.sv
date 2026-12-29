// gated clocks per stage with latch, chain in one array
module mx6(input clk, input [3:0] v, input [7:0] d, input te, output [7:0] q, output [3:0] o);
 logic [7:0] p [0:4]; logic [4:0] vl; logic [3:0] g, l;
 assign p[0]=d; assign vl[0]=v[0]&v[1];
 for (genvar i=0;i<4;i++) begin
  always_latch if (!clk) l[i] = vl[i] | te;
  assign g[i] = clk & l[i];
  always_ff @(posedge g[i]) p[i+1] <= p[i] + 8'(i);
  always_ff @(posedge clk) vl[i+1] <= vl[i] ^ v[i];
 end
 assign q=p[4]; assign o=vl[4:1];
endmodule
