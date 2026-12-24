module ag1_counter_next(input clk, input rst_n, input en, input clr, output reg [7:0] cnt, output reg [1:0] st);
  reg [7:0] nxt;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin cnt <= 8'd5; st <= 2'd0; end
    else begin
      nxt = cnt + 8'd1;
      if (en) cnt <= nxt;
      if (clr) cnt <= 8'd0;
      st <= {st[0], en};
    end
endmodule
