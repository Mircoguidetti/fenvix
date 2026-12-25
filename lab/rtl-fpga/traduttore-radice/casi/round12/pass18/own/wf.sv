module wf(input clk, input [31:0] rng, output logic [126:0] wide, output [142:0] xs, output [15:0] sh);
  function automatic logic [64:0] funcCat(); return 65'({64'hffff_ffff_ffff_ffff, 32'h8000_0000 / 32'(rng[7:0] | 8'h1)}); endfunction
  always @(posedge clk) wide <= 127'(funcCat());
  wire [127:0] xnorWide = 128'h1_0000_0000 ~^ 128'(rng[7:0] >= rng[15:8]);
  assign xs = {xnorWide, 15'h0}; assign sh = 16'(funcCat() >> 60);
endmodule
