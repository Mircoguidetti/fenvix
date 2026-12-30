module h4 (input clk, input rst, input [1:0] op, input [4:0] p, input [7:0] a, b, output logic [7:0] q, input [3:0] r);
  // a small buffer of 16 places: the pointer has one bit more, to tell full from empty
  logic [7:0] m [16];
  always_ff @(posedge clk) begin
    case (op)
      2'd0: m[p[3:0]] <= a;
      2'd1: m[p[3:0]] <= a + b;
      2'd2: m[p] <= b;          // here the author has forgotten to cut it
      default: m[p[3:0]] <= 8'd0;
    endcase
    q <= m[r];
  end
endmodule
