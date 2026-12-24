module C1g_macchina_a_stati(input clk, input [1:0] st, input [7:0] a, input [7:0] b, output reg [7:0] y, output reg v);
  // macchina con un solo processo: sum serve in due stati, uno dei due ha dimenticato di calcolarla
  reg [7:0] sum;
  always @(*) begin
    v = 0; y = 8'h0;
    case (st) 2'd0: begin sum = a + b; y = sum; end
              2'd1: begin y = {sum[0], sum[7:1]}; v = 1; end
              default: begin sum = a - b; v = sum[7]; end endcase
    sum = {a[3:0], b[3:0]}; if (st == 3) y = sum;
  end
endmodule
