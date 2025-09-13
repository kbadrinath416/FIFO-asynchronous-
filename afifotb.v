`include "afifo.v"
module tb;
	parameter WIDTH=8;
	parameter FIFO_SIZE=8;
	parameter PTR_WIDTH=$clog2(FIFO_SIZE);
	reg rd_clk,wr_clk,res,wr_en,rd_en;
	reg [WIDTH-1:0]wdata;
	wire [WIDTH-1:0]rdata;
	wire full,empty,overflow,underflow;
	integer i,j,k,l,wr_delay,rd_delay;
	reg [20*8-1:0]test;
	async_fifo dut(rd_clk,wr_clk,res,wr_en,rd_en,wdata,rdata,full,overflow,empty,underflow);
	always #5 wr_clk=~wr_clk;
	always #10 rd_clk=~rd_clk;
	initial begin
		wr_clk=0;
		rd_clk=0;
		res=1;
		wdata=0;
		wr_en=0;
		rd_en=0;
		repeat(2) @(posedge wr_clk);
		res=0;
		//write(10);
		//read(10);
		$value$plusargs("test=%0s",test);
		case(test)
			"full":begin
			write(FIFO_SIZE);
			end
			"overflow":begin
			write(FIFO_SIZE+1);
			end
			"empty":begin
			write(FIFO_SIZE);
			read(FIFO_SIZE);
			end
			"underflow":begin
			write(FIFO_SIZE);
			read(FIFO_SIZE+1);
			end
			"consecutive":begin
				fork
					begin
						for(k=0;k<10;k=k+1)begin
							write(1);
							wr_delay=$urandom_range(5,10);
							#(wr_delay);
						end
					end
					begin
						wait(empty==0);
						for(l=0;l<10;l=l+1) begin
							read(1);
							rd_delay=$urandom_range(5,10);
							#(rd_delay);
						end
					end
				join
				end	
		endcase
		#100;
		$finish;

		end
	task write(input integer num_writes);begin
		for(i=0;i<num_writes;i=i+1)begin
			@(posedge wr_clk);
			wr_en=1;
			wdata=$random;
		end
		@(posedge wr_clk);
			wr_en=0;
			wdata=0;
	end
	endtask
	task read(input integer num_writes);begin
		for(j=0;j<num_writes;j=j+1)begin
			@(posedge rd_clk);
			rd_en=1;
		end
		@(posedge rd_clk);
		rd_en=0;
	end
	endtask
endmodule

