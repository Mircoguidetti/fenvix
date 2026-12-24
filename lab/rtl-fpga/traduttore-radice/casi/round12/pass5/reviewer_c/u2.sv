module u2(input clk, input [3:0] x, z, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] t [0:1]; logic [7:0] s;
  always_ff @(posedge clk) begin
    s = 0;
    for (int i = 0; i < 4; i++) begin
      t[0] = t[1] + i[7:0]; if (x[i]) begin t[1] = a ^ t[0]; if (z[i]) continue; t[0][3:0] = b[3:0]; end
      else if (z[i]) begin t[0] = b; break; end
      t[1][i +: 2] = t[0][1:0]; s = s + t[1];
    end
    y <= s ^ t[0];
  end
endmodule
