module k03(input clk, input [1:0] a, output reg signed [31:0] t);
  // an ALU like decoder: operands from a small opcode
  reg signed [31:0] x, y;
  always @(posedge clk) begin
    case (a) 2'd0: begin x = 32'sh80000000; y = -1; end 2'd1: begin x = 100; y = 7; end 2'd2: begin x = -100; y = 7; end default: begin x = 1; y = 0; end endcase
    t <= x / y + (x ^ y) - (x & y);
  end
endmodule
