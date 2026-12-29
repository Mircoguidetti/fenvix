module d4(input clk,rst,input [7:0] a,b,input [2:0] m,output logic signed [8:0] o1,output logic [15:0] o2,output logic [7:0] o3,output logic o4,output logic signed [15:0] o5, output logic [9:0] o6);
 logic signed [7:0] sa,sb; assign sa=a, sb=b; logic signed [3:0] n; assign n=a[3:0];
 always_ff @(posedge clk) begin case(m) 0:o1<=sa+sb; 1:o1<=sa+b; 2:o1<=-sa; 3:o1<=sa>>>m[1:0]; 4:o1<=n*sb; 5:o1<=sa<b?1:-1; 6:o1<=(a>b)?sa:n; default:o1<=$signed(a[6:2])+n; endcase
  o2<={2{sa}}+(sa<0?-16'sd3:16'd9); o3<=(a+b)>>1; o4<=sa<sb ^ (a<b) ^ (n>-2) ^ (n>=8'd2); o5<=sa*sb+n; o6<=10'(sa)+10'(signed'({1'b0,b}))-{n,2'b0}; end
endmodule
