import React from 'react';
import { NavigationContainer } from '@react-navigation/native';
import { createStackNavigator } from '@react-navigation/stack';
import { useAuth } from '../context/AuthContext';
import { LoginScreen } from '../screens/LoginScreen';
import { SignupScreen } from '../screens/SignupScreen';
import { FamilyMemberHomeScreen } from '../screens/FamilyMemberHomeScreen';
import { CaregiverHomeScreen } from '../screens/CaregiverHomeScreen';
import { AdminHomeScreen } from '../screens/AdminHomeScreen';
import { ActivityIndicator, View } from 'react-native';

const Stack = createStackNavigator();

export const RootNavigator = () => {
  const { user, userRole, loading } = useAuth();

  if (loading) {
    return (
      <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center' }}>
        <ActivityIndicator size="large" color="#007AFF" />
      </View>
    );
  }

  return (
    <NavigationContainer>
      {!user ? (
        <Stack.Navigator
          screenOptions={{
            headerShown: false
          }}
        >
          <Stack.Screen name="Login" component={LoginScreen} />
          <Stack.Screen name="Signup" component={SignupScreen} />
        </Stack.Navigator>
      ) : (
        <Stack.Navigator
          screenOptions={{
            headerShown: true,
            headerTintColor: '#007AFF',
            headerTitleStyle: {
              fontWeight: 'bold'
            }
          }}
        >
          {userRole === 'Family Member' && (
            <Stack.Screen
              name="FamilyMemberHome"
              component={FamilyMemberHomeScreen}
              options={{ title: 'Family Member' }}
            />
          )}
          {userRole === 'Caregiver' && (
            <Stack.Screen
              name="CaregiverHome"
              component={CaregiverHomeScreen}
              options={{ title: 'Caregiver' }}
            />
          )}
          {userRole === 'Researcher/Admin' && (
            <Stack.Screen
              name="AdminHome"
              component={AdminHomeScreen}
              options={{ title: 'Researcher/Admin' }}
            />
          )}
        </Stack.Navigator>
      )}
    </NavigationContainer>
  );
};
