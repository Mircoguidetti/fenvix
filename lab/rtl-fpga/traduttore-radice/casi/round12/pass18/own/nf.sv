module nf(input clk, input reset, aw_valid, w_valid, output [31:0] o0, o1);
  reg r_valid; reg [31:0] addr[1:0]; reg [7:0] len[1:0];
  assign o0 = addr[0]; assign o1 = addr[1];
  always @(posedge clk) begin
    if (reset) begin
      r_valid <= 0;
      addr[0] <= '0;
    end
    else begin
      if (r_valid) begin
        addr[0] <= 32'h11111111;
        len[0] <= len[0] - 1;
      end
      if (w_valid) begin
        addr[0] <= 32'h22222222;
      end
      if (aw_valid) begin
        addr[0] <= 32'h33333333;
        len[0] <= 8'hff;
        if (w_valid) addr[0] <= 32'h44444444;
      end
    end
  end

endmodule
