module t(input clk, input a, input b, output logic [1:0] o, output logic [1:0] q);
  always_comb begin
    unique if (a) o = 1;
    else if (b)   o = 2;
    else          o = 0;
  end
  always_ff @(posedge clk) unique if (a) q <= 1; else if (b) q <= 2; else q <= 0;
endmodule
