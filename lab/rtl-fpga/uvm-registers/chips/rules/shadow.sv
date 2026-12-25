// the selector of the full_case is a variable of a named block, with the name of a register of the module that has nothing to do with it
module shadow(input clk, input rst, input [31:0] key, input [7:0] d, output reg [7:0] q, output reg [1:0] z);
  reg [1:0] sel, ph; reg [7:0] v;
  always @* begin : pick
    reg [1:0] sel;
    sel = ph;
    (* full_case *) case (sel) 2'd0: v = d; 2'd1: v = ~d; 2'd2: v = 8'h55; endcase
  end
  always @(posedge clk) if (rst) begin sel <= 0; ph <= 0; q <= 0; z <= 0; end
  else begin sel <= d[1:0]; z <= sel; ph <= ph == 2 ? 2'd0 : ph + 2'd1; q <= key == 32'hC0DE1234 ? v : 8'd0; end
endmodule
