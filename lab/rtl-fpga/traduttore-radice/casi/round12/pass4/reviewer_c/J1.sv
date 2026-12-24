module J1(input clk, input z, x, y, input [7:0] a, b, c, output logic [7:0] t [0:1]);
  always_ff @(posedge clk) begin : B0
    begin : B1
      if (z) t[1] <= 0;
      else begin t[0] <= a; t[1] <= b; if (x) disable B1; end
      if (y) begin t[0] <= c; disable B0; end
    end
  end
endmodule
