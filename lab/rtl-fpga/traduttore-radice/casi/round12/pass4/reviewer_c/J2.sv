module J2(input clk, input [2:0] z, x, y, input [7:0] a, b, c, output logic [7:0] t [0:1]);
  always_ff @(posedge clk)
    for (int i = 0; i < 3; i++) begin
      if (z[i]) t[1] <= 0;
      else begin
        t[0] <= a; t[1] <= b;
        if (x[i]) continue;
      end
      if (y[i]) begin t[0] <= c; break; end
    end
endmodule
