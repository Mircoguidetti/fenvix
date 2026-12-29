module t(input logic clk, rst, input logic [7:0] req, input logic rdy, input logic [7:0][11:0] din, output logic [7:0] gnt, output logic [11:0] dout, output logic vld);
 logic [2:0] ptr; wire [15:0] dbl = {req,req} & ~((16'd1 << ptr) - 16'd1); wire [15:0] g = dbl & -dbl; assign gnt = rdy ? g[7:0]|g[15:8] : '0;
 always_comb begin dout='0; for (int i=0;i<8;i++) dout |= {12{g[i]|g[i+8]}} & din[i]; end
 assign vld = |req;
 always_ff @(posedge clk) if (rst) ptr<=0; else if (rdy && vld) for (int i=0;i<8;i++) if (gnt[i]) ptr <= 3'(i+1);
endmodule
