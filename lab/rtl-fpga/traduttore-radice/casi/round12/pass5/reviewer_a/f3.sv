module f3(input clk, rst, input [1:0][3:0] wr, input [1:0] we, input [3:0] rd, output [1:0] v);
  logic [1:0][15:0] valid; 
  for (genvar w=0; w<2; w++) begin : g
    always_ff @(posedge clk) if (rst) valid[w] <= '0; else if (we[w]) valid[w][wr[w]] <= 1'b1;
    assign v[w] = valid[w][rd];
  end
endmodule
