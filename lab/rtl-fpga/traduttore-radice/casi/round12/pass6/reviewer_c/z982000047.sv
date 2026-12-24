module r982000047(input clk, input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);
logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;
always @(posedge clk) d <= ~d; assign gk = d;
always @(posedge clk or posedge rst) begin if (rst) begin v[1:0] = 0; end else begin v[1:0] = (a[2] ? a : (b | b));  end o3 <= (e ? {5'd0,i} : {7'd0,d}); end
always @(posedge clk or posedge rst) begin if (rst) begin v[4:2] = 0; end else begin v[4:2] = (a[2] ? (y + y) : {7'd0,v[i]});  end end
always @(posedge gk) begin v[7:5] = (a[2] ? (w | m[0]) : (a[2] ? {7'd0,d} : w));  end
always @(negedge clk) begin if (e) w[2] <= {5'd0,i}; for (int n = 0, q = i; n < 4; n++) begin if (n == 0 || e) w[6:0] <= ((e ? {5'd0,i} : b) ^ (m[i[1:0]] & m[0])); q = q + 1; end if (i[0]) w[2] <= ((e ? a : {7'd0,v[i]}) ^ (x + x)); else w[6:0] <= y;  end
always @(negedge clk) begin if ((i == 3)) w[7] <= ((e ? a : {7'd0,v[i]}) >> i[1:0]);  end
always @(posedge clk) begin if (b[7]) m[0] <= ((m[0] + {5'd0,i}) + m[i[1:0]]);  end
always @(posedge clk) begin if ((a < b)) m[1] <= {5'd0,i}; else m[1] <= (e ? {4'd0,v[7:4]} : m[i[1:0]]);  end
assign x = (e ? w : a);
always_comb begin y = x; if (e) y = v; y[2:0] = y[4:2]; end
assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;
endmodule

