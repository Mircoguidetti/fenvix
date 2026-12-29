module sub10 #(parameter int A=3, parameter type E=logic [A-1:0])(input logic clk, input E x[4], input logic [1:0] s, output E y[2], output E z);
 always_ff @(posedge clk) begin y[0]<=x[s]; y[1]<=y[0]; end always_comb begin z='0; foreach (x[i]) z ^= x[i]; end endmodule
module h10(input logic clk, input logic [3:0][4:0] a, input logic [1:0] s, output logic [4:0] y0,y1,z, output logic [4:0] w[2:3]);
 logic [4:0] x[4]; assign x='{a[3],a[1],a[2],a[0]}; logic [4:0] y[2]; sub10 #(.A(5)) u(.*); assign {y0,y1}={y[0],y[1]};
 logic [4:0] fifo[0:3]; always_ff @(posedge clk) begin fifo[0]<=z; fifo[1:3]<=fifo[0:2]; end assign w=fifo[2:3];
endmodule
