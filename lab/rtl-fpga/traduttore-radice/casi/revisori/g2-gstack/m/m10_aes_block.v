module q(input clk, input reset_n, input we, input [7:0] address, input [31:0] wd, output [127:0] o);
  reg [31:0] block_reg [0:3]; reg block_we; reg r;
  assign o = {block_reg[0], block_reg[1], block_reg[2], block_reg[3]};
  always @(posedge clk or negedge reset_n) begin : reg_update
    integer i;
    if (!reset_n) begin for (i = 0 ; i < 4 ; i = i + 1) block_reg[i] <= 32'h0; r <= 0; end
    else begin r <= we; if (block_we) block_reg[address[1:0]] <= wd; end
  end
  always @* begin block_we = 0; if (we) block_we = address[7:2] == 0; end
endmodule
