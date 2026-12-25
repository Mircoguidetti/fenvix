module t(input clk, input [2:0] a, input [7:0] d, output logic o); struct packed {logic [7:0][3:0] v; logic x;} m; always_ff @(posedge clk) begin m.v[a+1] <= d[3:0]; end assign o = ^m; endmodule
