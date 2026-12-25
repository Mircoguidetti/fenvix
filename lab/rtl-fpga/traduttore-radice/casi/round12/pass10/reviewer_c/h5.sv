module h5(input clk, input [7:0] a, b, input [95:0] w, v, input [4:0] s, output logic [7:0] y, output logic [95:0] z);
 logic [95:0] acc; int errs;
 always_ff @(posedge clk) begin y <= a - b; acc <= acc + w; z <= acc ^ v; end
 always_ff @(posedge clk) begin
  if (acc - v > w) begin errs <= errs + 1; $display("%h %h", acc - v, {3{w[31:0]}} ); end
  else assert (z !== 96'hx) else $fatal(1, "z %h", z);
  if ((a - b) >> s > 8'd3 && errs == 32'hffff_ffff) $stop;
 end
 always_comb if (&w && ^v) $warning("%d", acc[95 -: 7]);
endmodule
