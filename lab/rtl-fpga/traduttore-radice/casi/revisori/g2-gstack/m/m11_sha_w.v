module q(input clk, input reset_n, input init, input next, input [31:0] blk, output [31:0] w);
  reg [31:0] w_mem [0:15]; reg [3:0] c;
  assign w = w_mem[c];
  always @(posedge clk or negedge reset_n) begin : reg_update
    integer i;
    if (!reset_n) begin c <= 0; for (i = 0 ; i < 16 ; i = i + 1) begin w_mem[i] <= 32'h0; end end
    else begin if (next) c <= c + 1; if (init) w_mem[0] <= blk; else if (next) w_mem[15] <= w_mem[0] + blk; end
  end
endmodule
