module h1 (input clk, input c, input [3:0] n, input a, b, output logic [7:0] m);
  always_ff @(posedge clk)
    if (c) m[n[2:0]] <= a;
    else   m[n]      <= b;
endmodule
