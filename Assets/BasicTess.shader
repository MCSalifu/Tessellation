// Upgrade NOTE: replaced 'mul(UNITY_MATRIX_MVP,*)' with 'UnityObjectToClipPos(*)'

Shader "TessShader"{
	Properties{
		_MainTex("Main Texture", 2D) = "white" {}
		_Tess("Tessellation", Range(1, 64)) = 3
	}
	
	Subshader{
		Pass{
			CGPROGRAM
			#pragma vertex vert
			#pragma hull hull
			#pragma domain domain
			#pragma fragment frag
		
			sampler2D _MainTex;
			int _Tess;
			
			float4 vert (float4 vertex:POSITION, float4 inUV:TEXCOORD0, out float uv:TEXCOORD0):POSITION
			{
				uv = inUV;
				return vertex;
			}		
			
			struct PatchData{
				float4 vertex : POSITION;
				float4 uv : TEXCOORD0;
			};

			float PatchConstantFunc(InputPatch<PatchData, 3> patch, out float edge[3] : SV_TessFactor) : SV_InsideTessFactor{
				edge[0] = _Tess;
				edge[1] = _Tess;
				edge[2] = _Tess;
				return _Tess;
			}
		
			[domain ("tri")]
			[outputcontrolpoints (3)]
			[outputtopology ("triangle_cw")]
			[partitioning ("integer")]
			[patchconstantfunc ("PatchConstantFunc")]
			PatchData hull (InputPatch<PatchData, 3> patch, uint id: SV_OutputControlPointID){
				return patch[id];
			}

			[domain ("tri")]
			float4 domain (OutputPatch<PatchData, 3> patch, float3 bary : SV_DomainLocation, float edge[3] : SV_TessFactor, float insidetessfactor : SV_InsideTessFactor, out float4 uv : TEXCOORD0) : SV_POSITION{
				float4 vertex = (patch[0].vertex * bary.x) + (patch[1].vertex * bary.y) + (patch[2].vertex * bary.z);
				uv = (patch[0].uv * bary.x) + (patch[1].uv * bary.y) + (patch[2].uv * bary.z);
				vertex.y += sin(((vertex.x * vertex.x) + (vertex.z * vertex.z)) + _Time.y);
				return UnityObjectToClipPos(vertex);
			}
			
			fixed4 frag (float4 vertex: SV_POSITION, float4 uv : TEXCOORD0):SV_Target
			{
				return tex2D(_MainTex, uv);
			}
			
			ENDCG
		}
	}
}