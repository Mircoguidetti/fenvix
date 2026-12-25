module l1(input clk, input a, b, input [3:0] d, output logic [3:0] y, z);
  // a static variable of a named block, that keeps its value on some path; nobody reads the old value on purpose, but somebody outside reads it
  always_comb begin : blk
    static logic [3:0] t;
    if (a) t = d;
    y = b ? t : 4'd0;
  end
  assign z = blk.t;
endmodule
