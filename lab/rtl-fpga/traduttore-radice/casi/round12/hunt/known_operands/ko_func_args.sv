module ko_func_args(input clk, input m, input signed [31:0] a, output logic signed [31:0] q, r, s);
  function automatic signed [31:0] f(input signed [31:0] x, y, input [5:0] n); f = (x % y) + (x >>> n) + (x / y); endfunction
  always_comb begin q = f(-32'sd1000, 32'sd7, 6'd33); r = m ? f(32'sd5, -32'sd2, 6'd0) : f(a, 32'sd3, 6'd2); s = f(32'sh8000_0000, 32'sd1, 6'd31); end
endmodule
