module cima (input clk, input w, input a, input [3:0] d, output [3:0] q);
  reg [3:0] mem [0:1];
  always @(posedge clk) if (w) begin
    mem[0][3:2] <= d[3:2];
    mem[0][1:0] <= ~d[1:0];
    mem[1] <= 4'd9;
  end
  assign q = mem[a];
endmodule
