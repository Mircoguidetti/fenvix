module h5(input logic clk,rst, input logic [31:0] a,b, input logic st, output logic [31:0] q,r, output logic dn, bz);
 logic [5:0] n; logic [63:0] rq; logic [31:0] d; logic sg,sr; wire [32:0] t = rq[62:31]-{1'b0,d};
 always_ff @(posedge clk) if (rst) begin n<=0; dn<=0; end else begin dn<=0; if (st&&n==0) begin n<=32; rq<={32'b0,(a[31]?-a:a)}; d<=b[31]?-b:b; sg<=a[31]^b[31]; sr<=a[31]; end else if (n!=0) begin rq<=t[32]?{rq[62:0],1'b0}:{t[31:0],rq[30:0],1'b1}; n<=n-1; dn<=n==1; end end
 assign bz=n!=0; assign q=sg?-rq[31:0]:rq[31:0]; assign r=sr?-rq[63:32]:rq[63:32];
endmodule
