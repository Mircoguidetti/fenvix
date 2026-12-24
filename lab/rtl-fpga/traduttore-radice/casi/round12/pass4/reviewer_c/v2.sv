// the table is given a value only under the enable, by all the exits
module v2(input clk, input en, input [7:0] v, l, input [2:0] i, input [7:0] a, b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t [0:7];
  always_comb begin
    y = 0; z = 0;
    if (en) begin
      for (int k=0;k<8;k++) t[k] = b;
      for (int k=0;k<8;k++) begin if (!v[k]) begin t[k] = 8'(k); continue; end if (l[k]) begin t[k] = a; break; end t[k] = a ^ 8'(k); end
      y = t[i]; z = t[3];
    end else for (int k=0;k<8;k++) t[k] = a;
  end
endmodule
