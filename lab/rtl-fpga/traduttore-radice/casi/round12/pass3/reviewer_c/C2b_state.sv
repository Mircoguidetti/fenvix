module C2b_state(input clk, input load, input [1:0] op, next, input [7:0] a, b, output logic [7:0] y);
  logic [1:0] sel;
  always @* begin
    if (load) sel = op;
    case (sel)
      2'd0: y = a + b;
      2'd1: y = a - b;
      2'd2: y = a & b;
      default: y = a;
    endcase
    sel = next;
  end
endmodule
