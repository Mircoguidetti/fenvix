module C2b(input clk, input [1:0] req, input last, sel, input [7:0] a, d, output [7:0] t0, t1);
  logic [7:0] t [0:1];
  always_comb begin
    t[0] = 8'h11; t[1] = 8'h22;
    for (int i = 0; i < 2; i++) begin
      if (!req[i]) begin t[i] = 8'h0; continue; end
      t[sel] = d;
      if (last) begin t[0] = a; break; end
    end
  end
  assign t0 = t[0]; assign t1 = t[1];
endmodule
