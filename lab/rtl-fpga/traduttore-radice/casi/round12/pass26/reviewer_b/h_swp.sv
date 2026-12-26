//C clk=2
module swp(input clk, input ld, input [31:0] d, output logic [31:0] o, output logic [3:0][7:0] p);
  logic [7:0] m [4]; typedef logic [7:0] arr_t [4]; 
  function automatic arr_t rev(input arr_t x); for (int i = 0; i < 4; i++) rev[i] = x[3-i]; endfunction
  always_ff @(posedge clk) if (ld) {>>{m}} <= d; else begin m[0] <= m[1]; m[1] <= m[0]; m[2] <= m[3] ; m[3] <= m[2] + 1; end
  assign o = {m[0], m[1], m[2], m[3]}; always_ff @(posedge clk) begin p[0] <= d[7:0]; for (int i = 1; i < 4; i++) p[i] <= p[i-1] + p[3-i]; end
endmodule
