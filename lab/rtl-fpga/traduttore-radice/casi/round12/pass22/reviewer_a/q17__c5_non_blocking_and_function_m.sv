// c5 non blocking and function mix struct return
module t(input clk, input [15:0] a, output logic [15:0] g, h); typedef struct packed {logic [7:0] lo; logic [7:0] hi;} s; function automatic s sw(input s x); sw.lo = x.hi; sw.hi = x.lo; endfunction always_ff @(posedge clk) begin g <= sw(a); h <= {a[7:0], a[15:8]}; end endmodule
