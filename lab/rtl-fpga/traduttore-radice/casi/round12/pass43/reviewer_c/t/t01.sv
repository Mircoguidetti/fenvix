module t01(input clk, rst, input [3:0] v, input [3:0][15:0] d, output logic [15:0] y, output logic [3:0] g); // unique if chain, onehot mux with generate function, wide OR reduce
 always_ff @(posedge clk) if (rst) y <= '0; else unique if (v[0]) y <= d[0]; else if (v[1]) y <= d[1]; else if (v[2]) y <= d[2]; else y <= d[3]; assign g = v & (~v + 4'd1); endmodule
