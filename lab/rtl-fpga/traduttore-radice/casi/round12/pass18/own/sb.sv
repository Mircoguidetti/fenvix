module sb(input clk, input [2:0] i, input [7:0] d, output logic [7:0] y, output [7:0] o0, o1, o2, o3, o4, output logic [7:0] r);
  logic [7:0] arr [0:4];
  initial begin y = 0; r = 0; for (int k = 0; k < 5; k++) arr[k] = 0; end
  function [7:0] get(input [7:0] k); y = y + 1; get = k; endfunction
  always @(posedge clk) begin
    arr[get(i)] = d;
    r = arr[get(i ^ 1)];
    arr[get(i + 1) % 8'd6] = 3;
  end
  assign {o0, o1, o2, o3, o4} = {arr[0], arr[1], arr[2], arr[3], arr[4]};
endmodule
