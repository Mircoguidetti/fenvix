// a history bit kept in the same vector: hist[1] takes the old hist[0]
module T6(input clk, input [3:0] a, input [1:0] i, input s, output [3:0] o, output logic [3:0] m);
  logic [3:0] t;
  always @* begin
    t[0] = s; 
    m = 0; m[i] = s;
    t[3] = t[2]; t[2] = a[1]; t[1] = a[0];
  end
  assign o = t;
endmodule
