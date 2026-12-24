module mux1(input s, input [3:0] x, z,
            output reg [3:0] o);
  always @(s or x or z) o = s ? x : z;
endmodule
