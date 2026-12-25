//T d_arreq
module d_arreq(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
logic [7:0] p[2],q[2]; always_ff @(posedge clk) begin p[i[0]]<=a; q[i[1]]<=b; end assign y={7'b0,p==q}; assign z={15'b0,p!=q};
endmodule
