#ifdef GL_ES
precision mediump float;
#endif

#define PI 3.14159265359

uniform vec2 u_resolution;
uniform vec2 u_mouse;
uniform float u_time;
uniform float magnitudes[256];

vec3 getEffect(vec2 center,vec2 pos,float intensity){
    vec2 diff=abs(center-pos);
    
    float manhathanDistance=(diff.x+diff.y)*2.;
    float mathDistance=distance(center,pos)*2.;
    
    float actualDis=(diff.x*diff.x+diff.y*diff.y)*2.;
    float r=1.*intensity;
    
    // color=vec3(1.-manhathanDistance);
    // color=vec3(1.-mathDistance);
    
    // color=vec3(smoothstep(r, 0., manhathanDistance));
    // color=vec3(smoothstep(r, 0., mathDistance));
    
    // return vec3(smoothstep(r,0.,mathDistance),smoothstep(r,0.,manhathanDistance),smoothstep(r,0.,mathDistance));
    return vec3(step(mathDistance, r));
}

void main(){
    vec2 pos=gl_FragCoord.xy/u_resolution.xy;
    vec2 mouseNormal=u_mouse.xy/u_resolution.xy;
    
    // vec2 ratio = u_resolution.x/u_resolution.y;
    
    vec3 color=vec3(0.);
    
    vec2 center=vec2(.5);
    
    vec3 effect=getEffect(center,pos,.4) + getEffect(mouseNormal,pos,.4);
    
    color=effect;
    
    // color=vec3(1.-value,1.-distanceFromCenter,0);
    // color=vec3(step(value, r * r));
    
    // color=vec3(smoothstep(0.,1.,pos.x));
    // color = vec3(step(.5, pos.x));
    
    // color=vec3(smoothstep(0.,distanceFromCenter,.1));
    // color=vec3(1. - distanceFromCenter);
    
    gl_FragColor=vec4(color,1.);
}

//     vec2 st=gl_FragCoord.xy/u_resolution.xy;
// st.x*=u_resolution.x/u_resolution.y;

