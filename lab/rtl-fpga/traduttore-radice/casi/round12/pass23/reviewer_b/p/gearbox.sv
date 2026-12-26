module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [15:0] bf; logic [3:0] cn; always_ff @(posedge clk) if(rst) begin bf<=0; cn<=0; end else begin automatic logic [15:0] t=bf; automatic logic [3:0] c=cn; if (c>=5) begin t>>=5; c-=5; end if (b[0]&&c<=8) begin t|=16'(a)<<c; c+=8; end bf<=t; cn<=c; end assign y={bf,cn};
logic [15:0] b2; logic [3:0] c2; wire [15:0] t1=c2>=5?b2>>5:b2; wire [3:0] d1=c2>=5?c2-4'd5:c2; always_ff @(posedge clk) if (rst) begin b2<=0;c2<=0; end else begin b2<=b[0]&&d1<=8?t1|(16'(a)<<d1):t1; c2<=b[0]&&d1<=8?d1+4'd8:d1; end assign r={b2,c2};

endmodule
