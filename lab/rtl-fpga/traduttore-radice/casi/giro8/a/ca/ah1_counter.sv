module ah1_counter(input clk, input rst_n, input en, input clr, input [7:0] step, output reg [7:0] cnt, output reg seen);
  reg go;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin cnt <= 8'd5; seen <= 1'b0; end
    else begin
      go = en & ~clr;
      if (go) cnt <= cnt + step;
      if (clr) cnt <= 8'd0;
      seen <= go;
    end
endmodule
