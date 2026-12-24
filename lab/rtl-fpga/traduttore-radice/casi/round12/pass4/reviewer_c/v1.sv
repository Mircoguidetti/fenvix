// comb: table filled in a loop with continue/break under an enable, then read
module v1(input clk, input en, input [7:0] v, l, input [2:0] i, input [7:0] a, b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] t [0:7];
  always_comb begin
    y = 0; z = 0;
    for (int k=0;k<8;k++) t[k] = b;
    if (en) begin
      for (int k=0;k<8;k++) begin if (!v[k]) begin t[k] = 8'(k); continue; end if (l[k]) begin t[k] = a; break; end t[k] = a ^ 8'(k); end
      y = t[i]; z = t[3];
    end
  end
endmodule
