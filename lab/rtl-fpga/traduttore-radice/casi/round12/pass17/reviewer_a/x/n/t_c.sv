interface ti(input clk); logic [7:0] tab = 8'h5a; function automatic [7:0] f(input [3:0] s); return tab ^ {4'd0, s}; endfunction always_ff @(posedge clk) tab <= tab + 1; endinterface
module t_c(input clk, input [7:0] a, output logic [7:0] y); ti i(clk); always @* y = i.f(a[3:0]); endmodule
