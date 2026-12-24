module C1c_comb(input clk, input a, b, input [7:0] d, output logic [7:0] y);
  logic [7:0] t [0:1];
  always_comb begin
    t[0] = 8'd7; t[1] = 8'd9;
    begin : blk
      if (a) disable blk;
      if (b) begin t[0] = d; disable blk; end
      t[0] = ~d;
    end
    y = t[0] ^ t[1];
  end
endmodule
