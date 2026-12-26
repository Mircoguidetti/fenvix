//# fixed_point
module t(input clk, input signed [15:0] x, output logic [31:0] y, output logic [31:0] y0);
  // y = bias + x * 3 / 8 : the same function for the value at reset and for the data path
  function automatic logic [31:0] scale(input logic signed [15:0] v);
    return 32'h0001_0000 + 32'((v * 3) >>> 3);
  endfunction
  localparam logic [31:0] RESET = scale(-16'sd800);
  initial y = RESET;
  always_ff @(posedge clk) y <= scale(x);
  assign y0 = RESET;
endmodule
