interface bus_if #(parameter N=4)(input logic clk); logic [7:0] d [0:N]; logic [N:0] v; endinterface
module t(input logic clk, input logic [7:0] x, input logic v, input logic [1:0] s, output logic [7:0] y, output logic o);
 bus_if #(4) b(clk); assign b.d[0]=x; assign b.v[0]=v;
 always_ff @(posedge clk) for (int i=0;i<4;i++) begin b.d[i+1] <= b.d[i]; b.v[i+1] <= b.v[i]; end
 assign y=b.d[s]; assign o=b.v[4]; endmodule